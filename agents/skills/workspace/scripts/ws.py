#!/usr/bin/env python3
"""Workspace: a git worktree copy of the current branch. Work moves between it and the main folder by handoffs.

Commands: list (alias: status), scan, configure, new (alias: create), switch, review, rework, sync, close. Run from inside the repository.
Exit codes: 0 done, 1 error, 2 conflict (nothing changed), 3 first `new` needs `configure`,
4 no --name: the user chooses the workspace from the list (nothing changed).

State lives in <git-common-dir>/claude-workspaces/<name>/state.json:
  base      commit of the main folder at `new`; the snapshot is relative to it
  snapshot  {path: signature} of files that git sees and that differ from base at the last handoff
            (None = absent); a path not in the snapshot had the base content
  ws_head   HEAD of the workspace after the last handoff; a different HEAD means the workspace has commits
"""

import argparse
import filecmp
import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import sys
from collections import Counter
from pathlib import Path

WORKTREES = ".claude/worktrees"
STATE_DIR = "claude-workspaces"
BIG_BYTES = int(os.environ.get("WS_BIG_BYTES", 100 * 1024 * 1024))
EXIT_ERROR, EXIT_CONFLICT, EXIT_CONFIGURE, EXIT_CHOOSE = 1, 2, 3, 4


class Fail(Exception):
    pass


class Choose(Exception):
    """A command uses an existing workspace and no name was given: the user chooses it."""

    def __init__(self, states):
        super().__init__()
        self.states = states


def run_git(cwd, *args):
    r = subprocess.run(["git", "-C", str(cwd), *args], capture_output=True)
    if r.returncode != 0:
        raise Fail(f"git {' '.join(args)}: {r.stderr.decode(errors='replace').strip()}")
    return r.stdout


def git(cwd, *args):
    return run_git(cwd, *args).decode().strip()


def git_paths(cwd, *args, dirs=False):
    """NUL-separated path list. Entries with a trailing slash are directories (nested repositories)."""
    paths = [os.fsdecode(p) for p in run_git(cwd, *args).split(b"\0") if p]
    return paths if dirs else [p for p in paths if not p.endswith("/")]


# --- repository and state -------------------------------------------------------------------------------------------

def main_root():
    first = git(Path.cwd(), "worktree", "list", "--porcelain").splitlines()[0]
    return Path(first.split(" ", 1)[1])


def common_dir(main):
    return Path(git(main, "rev-parse", "--path-format=absolute", "--git-common-dir"))


def current_branch(main):
    r = subprocess.run(["git", "-C", str(main), "symbolic-ref", "--short", "-q", "HEAD"], capture_output=True, text=True)
    return r.stdout.strip() or "(detached)"


def state_file(main, name):
    return common_dir(main) / STATE_DIR / name / "state.json"


def all_states(main):
    d = common_dir(main) / STATE_DIR
    return [json.loads(f.read_text()) for f in sorted(d.glob("*/state.json"))]


def save(st):
    f = state_file(Path(st["main"]), st["name"])
    f.parent.mkdir(parents=True, exist_ok=True)
    tmp = f.with_suffix(".tmp")
    tmp.write_text(json.dumps(st, indent=1, sort_keys=True))
    tmp.replace(f)


def inside(path, root):
    path, root = Path(path).resolve(), Path(root).resolve()
    return path == root or root in path.parents


def describe(st):
    here = " (current folder)" if inside(Path.cwd(), st["workspace"]) else ""
    return f"{st['name']}: phase={st['phase']} branch={st['branch']} path={st['workspace']}{here}"


def pick(main, name, handoff=True, use_current=False):
    """The named workspace. Without a name and with use_current, the open workspace of the session folder:
    the agent works in it, so the user means it. Otherwise the open workspaces that fit go to the user to choose,
    also when only one fits: the commands are dangerous (close removes the workspace), so the script never guesses.

    A handoff takes only workspaces of the current branch, because sync stops on a different branch.
    """
    states = all_states(main)
    if name:
        for st in states:
            if st["name"] == name:
                return st
        raise Fail(f"no workspace '{name}'")
    open_states = [st for st in states if st["phase"] != "closed"]
    if use_current:
        for st in open_states:
            if inside(Path.cwd(), st["workspace"]):
                return st
    branch = current_branch(main)
    fit = [st for st in open_states if not handoff or st["branch"] == branch]
    if fit:
        raise Choose(sorted(fit, key=lambda st: (not inside(Path.cwd(), st["workspace"]), st["branch"] != branch)))
    if not open_states:
        raise Fail("no open workspace in this repository")
    raise Fail(f"no open workspace for branch '{branch}', only: "
               + ", ".join(f"{st['name']} ({st['branch']})" for st in open_states)
               + ". Switch back to the branch of the workspace first.")


def current(main):
    """The open workspace of the session folder. review, rework and sync run only there: they do not move the session."""
    for st in all_states(main):
        if st["phase"] != "closed" and inside(Path.cwd(), st["workspace"]):
            return st
    raise Fail("the session is not in a workspace. review, rework and sync run only in the workspace of the agent. "
               "To move the session to a workspace, use switch.")


def excludes(main):
    """Configured excludes, or None when `configure` never ran in this repository."""
    def get(*key):
        r = subprocess.run(["git", "-C", str(main), "config", "--local", *key], capture_output=True, text=True)
        return r.stdout.splitlines() if r.returncode == 0 else []
    if get("--get", "workspace.configured") != ["true"]:
        return None
    return get("--get-all", "workspace.exclude")


# --- files -----------------------------------------------------------------------------------------------------------

def sig(path):
    """Content signature of a file or symlink; None if absent, 'dir' if a directory."""
    try:
        st = os.lstat(path)
    except (FileNotFoundError, NotADirectoryError):
        return None
    if stat.S_ISLNK(st.st_mode):
        return "l:" + os.readlink(path)
    if not stat.S_ISREG(st.st_mode):
        return "dir"
    h = hashlib.sha1()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return ("x:" if st.st_mode & 0o111 else "f:") + h.hexdigest()


def visible(root):
    """Files that git sees: tracked and untracked, not ignored."""
    return set(git_paths(root, "ls-files", "-z", "--cached", "--others", "--exclude-standard"))


def changed(root, base):
    """Files that git sees and that differ from base: committed after base, staged, unstaged, untracked."""
    diff = git_paths(root, "diff", "--name-only", "--no-renames", "-z", base, "--")
    return set(diff) | set(git_paths(root, "ls-files", "-z", "--others", "--exclude-standard"))


def walk(root, prune, skip, errors):
    """Relative paths of files and symlinks under root, except pruned paths and their content."""
    def on_error(e):
        errors.append(os.path.relpath(e.filename, root))
    for dirpath, dirnames, filenames in os.walk(root, onerror=on_error):
        rel_dir = os.path.relpath(dirpath, root)
        rel_dir = "" if rel_dir == "." else rel_dir + "/"
        keep = []
        for d in dirnames:
            if rel_dir + d in prune:
                continue
            if os.path.islink(os.path.join(dirpath, d)):
                filenames.append(d)
            else:
                keep.append(d)
        dirnames[:] = keep
        for f in filenames:
            rel = rel_dir + f
            if rel not in skip and rel not in prune:
                yield rel


def copy(src_root, dst_root, rel):
    src, dst = Path(src_root, rel), Path(dst_root, rel)
    if dst.is_dir() and not dst.is_symlink():
        raise IsADirectoryError(f"{dst} is a directory")
    dst.parent.mkdir(parents=True, exist_ok=True)
    if os.path.lexists(dst):
        dst.unlink()
    if src.is_symlink():
        os.symlink(os.readlink(src), dst)
    else:
        shutil.copy2(src, dst)


def remove(root, rel):
    p = Path(root, rel)
    if p.is_symlink() or p.is_file():
        p.unlink()
    parent = p.parent
    while parent != Path(root) and parent.is_dir() and not any(parent.iterdir()):
        parent.rmdir()
        parent = parent.parent


def same(a, b):
    sa, sb = os.lstat(a), os.lstat(b)
    if stat.S_ISLNK(sa.st_mode) or stat.S_ISLNK(sb.st_mode):
        return stat.S_ISLNK(sa.st_mode) and stat.S_ISLNK(sb.st_mode) and os.readlink(a) == os.readlink(b)
    if sa.st_size != sb.st_size:
        return False
    return sa.st_mtime_ns == sb.st_mtime_ns or filecmp.cmp(a, b, shallow=False)


def top(rel):
    return rel.split("/", 1)[0]


def size_of(path):
    """Bytes and the number of unreadable entries under path."""
    if path.is_symlink() or path.is_file():
        return path.lstat().st_size, 0 if os.access(path, os.R_OK) else 1
    total, bad = 0, []
    for rel in walk(path, set(), set(), bad):
        p = os.path.join(path, rel)
        try:
            total += os.lstat(p).st_size
            if not os.path.islink(p) and not os.access(p, os.R_OK):
                bad.append(rel)
        except OSError:
            bad.append(rel)
    return total, len(bad)


def human(n):
    for unit in ("B", "KB", "MB", "GB"):
        if n < 1024 or unit == "GB":
            return f"{n:.0f} {unit}" if unit == "B" else f"{n:.1f} {unit}"
        n /= 1024


# --- sync ------------------------------------------------------------------------------------------------------------

def sync(st, phase):
    """Handoff: move changes in both directions. Returns an exit code."""
    main, ws = Path(st["main"]), Path(st["workspace"])
    if not ws.is_dir():
        raise Fail(f"workspace folder is missing: {ws}")
    branch = current_branch(main)
    if branch != st["branch"]:
        raise Fail(f"main folder is on '{branch}', the workspace started from '{st['branch']}'. Switch back first.")
    ws_head = git(ws, "rev-parse", "HEAD")
    if ws_head != st["ws_head"]:
        raise Fail(f"the workspace has commits after {st['ws_head'][:10]}. A handoff moves only uncommitted work. "
                   "Ask the user what to do with the commits.")

    base, snap = st["base"], st["snapshot"]
    cm, cw = changed(main, base), changed(ws, base)
    to_main, to_ws, conflicts, skipped = [], [], [], []
    for rel in sorted(cm | cw | set(snap)):
        sm, sw = sig(main / rel), sig(ws / rel)
        if sm == sw:
            continue
        if "dir" in (sm, sw):
            skipped.append(rel)
            continue
        dm = sm != snap[rel] if rel in snap else rel in cm
        dw = sw != snap[rel] if rel in snap else rel in cw
        if dm != dw:
            (to_main if dw else to_ws).append(rel)
        else:
            conflicts.append(rel)
    if conflicts:
        print("CONFLICT: changed in the main folder and in the workspace since the last handoff. Nothing changed.")
        print(f"  main folder: {main}\n  workspace:   {ws}")
        for rel in conflicts:
            print(f"  {rel}")
        return EXIT_CONFLICT

    moves = {"workspace → main": [], "main → workspace": []}
    for rel, src, dst, key in [(r, ws, main, "workspace → main") for r in to_main] + \
                              [(r, main, ws, "main → workspace") for r in to_ws]:
        if not os.path.lexists(src / rel):
            remove(dst, rel)
            moves[key].append(f"D {rel}")
        else:
            moves[key].append(f"{'M' if os.path.lexists(dst / rel) else 'A'} {rel}")
            copy(src, dst, rel)

    ignored, errors = sync_ignored(main, ws, excludes(main) or [], visible(main) | visible(ws))

    main_head = git(main, "rev-parse", "HEAD")
    if main_head != ws_head:
        git(ws, "update-ref", "--no-deref", "HEAD", main_head)
        git(ws, "read-tree", main_head)
    st.update(phase=phase, ws_head=main_head, snapshot={rel: sig(main / rel) for rel in changed(main, base)})
    save(st)

    print(f"handoff done, workspace '{st['name']}' phase: {phase}")
    print(f"  main folder: {main}\n  workspace:   {ws}")
    for key, items in moves.items():
        print(f"{key} ({len(items)}):")
        for item in items:
            print(f"  {item}")
    for key, counts in ignored.items():
        if counts:
            print(f"ignored files {key}: " + ", ".join(f"{d} ({n})" for d, n in sorted(counts.items())))
    if skipped:
        print("skipped (a directory on one side): " + ", ".join(skipped))
    if errors:
        print(f"unreadable, not copied: {len(errors)} entries, first: {errors[0]}")
    return 0


def sync_ignored(main, ws, exclude, vis):
    """Ignored files: the newer copy wins, nothing is deleted."""
    prune = {".git", WORKTREES, *exclude}
    errors = []
    in_main, in_ws = set(walk(main, prune, vis, errors)), set(walk(ws, prune, vis, errors))
    moved = {"workspace → main": Counter(), "main → workspace": Counter()}
    for rel in sorted(in_main | in_ws):
        if rel not in in_ws:
            src, dst, key = main, ws, "main → workspace"
        elif rel not in in_main:
            src, dst, key = ws, main, "workspace → main"
        else:
            try:
                if same(main / rel, ws / rel):
                    continue
                newer_main = os.lstat(main / rel).st_mtime_ns > os.lstat(ws / rel).st_mtime_ns
            except OSError:
                errors.append(rel)
                continue
            src, dst, key = (main, ws, "main → workspace") if newer_main else (ws, main, "workspace → main")
        try:
            copy(src, dst, rel)
            moved[key][top(rel)] += 1
        except OSError:
            errors.append(rel)
    return moved, errors


# --- commands --------------------------------------------------------------------------------------------------------

def scan_rows(main):
    entries = git_paths(main, "ls-files", "-z", "--others", "--ignored", "--exclude-standard", "--directory", dirs=True)
    rows = []
    for e in entries:
        rel = e.rstrip("/")
        if rel == WORKTREES or rel.startswith(WORKTREES + "/"):
            continue
        size, bad = size_of(main / rel)
        rows.append((size, rel, bad))
    return sorted(rows, reverse=True)


def print_scan(main):
    rows = scan_rows(main)
    flagged = [r for r in rows if r[0] >= BIG_BYTES or r[2]]
    rest = sum(r[0] for r in rows if r not in flagged)
    print(f"ignored entries, large (>= {human(BIG_BYTES)}) or unreadable:")
    for size, rel, bad in flagged:
        print(f"  {human(size):>9}  {rel}" + (f"  [{bad} unreadable]" if bad else ""))
    print(f"other ignored entries: {len(rows) - len(flagged)}, {human(rest)}")
    print(f"configured excludes: {excludes(main)}")
    return flagged


def cmd_new(main, name):
    name = name or re.sub(r"[^A-Za-z0-9._-]+", "-", current_branch(main)).strip("-.") or "workspace"
    ws = main / WORKTREES / name
    if state_file(main, name).exists() or os.path.lexists(ws):
        raise Fail(f"workspace '{name}' exists: {ws}")
    exclude = excludes(main)
    if exclude is None:
        if print_scan(main):
            print("\nFirst workspace in this repository. Ask the user which entries to skip, then run "
                  "`configure --exclude <path> ...` (no --exclude: copy all) and `new` again.")
            return EXIT_CONFIGURE
        exclude = []

    info_exclude = common_dir(main) / "info" / "exclude"
    line = f"/{WORKTREES}/"
    text = info_exclude.read_text() if info_exclude.exists() else ""
    if line not in text.splitlines():
        info_exclude.parent.mkdir(exist_ok=True)
        info_exclude.write_text(text + ("\n" if text and not text.endswith("\n") else "") + line + "\n")

    base = git(main, "rev-parse", "HEAD")
    git(main, "worktree", "add", "--detach", "--no-checkout", str(ws), base)
    try:
        vis = visible(main)
        n_vis = 0
        for rel in sorted(vis):
            p = main / rel
            if os.path.lexists(p) and (p.is_symlink() or not p.is_dir()):
                copy(main, ws, rel)
                n_vis += 1
        errors, n_ign, bytes_ign = [], 0, 0
        for rel in walk(main, {".git", WORKTREES, *exclude}, vis, errors):
            try:
                copy(main, ws, rel)
                n_ign += 1
                bytes_ign += os.lstat(main / rel).st_size
            except OSError:
                errors.append(rel)
        git(ws, "read-tree", base)
        subprocess.run(["git", "-C", str(ws), "update-index", "-q", "--refresh"], capture_output=True)
    except BaseException:
        subprocess.run(["git", "-C", str(main), "worktree", "remove", "--force", str(ws)], capture_output=True)
        raise

    save({"name": name, "main": str(main), "workspace": str(ws), "branch": current_branch(main), "base": base,
          "ws_head": base, "phase": "working", "snapshot": {rel: sig(main / rel) for rel in changed(main, base)}})
    print(f"workspace '{name}' created, phase: working")
    print(f"  path: {ws}")
    print(f"  from: {current_branch(main)} @ {base[:10]}, with uncommitted changes")
    print(f"  copied: {n_vis} files that git sees, {n_ign} ignored files ({human(bytes_ign)})")
    if exclude:
        print(f"  skipped (configured excludes): {', '.join(exclude)}")
    if errors:
        print(f"  unreadable, not copied: {len(errors)} entries, first: {errors[0]}")
    return 0


def cmd_switch(main, st):
    """The agent continues in the workspace. A handoff needs the main folder on the workspace branch:
    on a different branch, only the phase changes."""
    branch = current_branch(main)
    if branch == st["branch"]:
        return sync(st, "working")
    ws = Path(st["workspace"])
    if not ws.is_dir():
        raise Fail(f"workspace folder is missing: {ws}")
    st["phase"] = "working"
    save(st)
    print(f"no handoff: main folder is on '{branch}', the workspace started from '{st['branch']}'. Files not changed.")
    print(f"workspace '{st['name']}' phase: working")
    print(f"  main folder: {main}\n  workspace:   {ws}")
    return 0


def cmd_close(main, st):
    ws = Path(st["workspace"])
    if inside(Path.cwd(), ws):
        raise Fail("the session is inside the workspace. Leave it first (ExitWorktree action=keep).")
    code = sync(st, "closed")
    if code:
        return code
    git(main, "worktree", "remove", "--force", str(ws))
    shutil.rmtree(state_file(main, st["name"]).parent)
    print(f"workspace '{st['name']}' removed. All changes are uncommitted in '{st['branch']}': {main}")
    return 0


def cmd_list(main):
    print(f"main folder: {main}, branch: {current_branch(main)}")
    states = all_states(main)
    if not states:
        print("no workspace")
    for st in states:
        print("  " + describe(st))
    return 0


def cmd_configure(main, exclude):
    subprocess.run(["git", "-C", str(main), "config", "--local", "--unset-all", "workspace.exclude"],
                   capture_output=True)
    for e in exclude:
        git(main, "config", "--local", "--add", "workspace.exclude", e.strip("/"))
    git(main, "config", "--local", "workspace.configured", "true")
    print(f"excludes saved: {excludes(main)}")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("list", aliases=["status"], help="list workspaces and their phase")
    sub.add_parser("scan", help="show large or unreadable ignored entries")
    p = sub.add_parser("configure", help="save the ignored paths that new does not copy")
    p.add_argument("--exclude", action="append", default=[], metavar="PATH")
    sub.add_parser("new", aliases=["create"], help="create a workspace from the current branch").add_argument("--name")
    for cmd, text in [("switch", "handoff to the workspace; no handoff if the main folder is on a different branch"),
                      ("close", "last handoff, then remove the workspace")]:
        sub.add_parser(cmd, help=text).add_argument("--name")
    sub.add_parser("review", help="handoff to the main folder, run in the workspace")
    sub.add_parser("rework", help="handoff to the workspace, run in the workspace")
    sub.add_parser("sync", help="the same handoff as rework, run in the workspace")
    args = parser.parse_args()

    try:
        root = main_root()
        if args.cmd in ("list", "status"):
            return cmd_list(root)
        if args.cmd == "scan":
            print_scan(root)
            return 0
        if args.cmd == "configure":
            return cmd_configure(root, args.exclude)
        if args.cmd in ("new", "create"):
            return cmd_new(root, args.name)
        if args.cmd in ("review", "rework", "sync"):
            return sync(current(root), "review" if args.cmd == "review" else "working")
        st = pick(root, args.name, handoff=args.cmd == "close", use_current=args.cmd == "switch")
        if args.cmd == "switch":
            return cmd_switch(root, st)
        return cmd_close(root, st)
    except Choose as e:
        print("CHOOSE: no --name. Ask the user which workspace, "
              "then run the same command again with --name. Nothing changed.")
        for st in e.states:
            print("  " + describe(st))
        return EXIT_CHOOSE
    except Fail as e:
        print(f"ERROR: {e}", file=sys.stderr)
        return EXIT_ERROR


if __name__ == "__main__":
    sys.exit(main())
