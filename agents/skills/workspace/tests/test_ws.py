"""Tests for scripts/ws.py on temporary git repositories. Run: python3 -m unittest discover -s tests"""

import json
import os
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path

WS = Path(__file__).resolve().parents[1] / "scripts" / "ws.py"


def sh(cwd, *args):
    return subprocess.run(args, cwd=cwd, check=True, capture_output=True, text=True).stdout


class WorkspaceTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.main = Path(self.tmp.name, "repo")
        self.main.mkdir()
        sh(self.main, "git", "init", "-q", "-b", "feature")
        sh(self.main, "git", "config", "user.email", "t@t")
        sh(self.main, "git", "config", "user.name", "t")
        self.write(self.main, ".gitignore", "ignored/\n.env\nbig/\n")
        self.write(self.main, "a.txt", "a\n")
        self.write(self.main, "b.txt", "b\n")
        self.write(self.main, "sub/c.txt", "c\n")
        self.write(self.main, "run.sh", "#!/bin/sh\n")
        os.chmod(self.main / "run.sh", 0o755)
        sh(self.main, "git", "add", "-A")
        sh(self.main, "git", "commit", "-qm", "base")
        self.base_head = sh(self.main, "git", "rev-parse", "HEAD").strip()
        # Uncommitted state of the main folder before new
        self.write(self.main, "a.txt", "a user\n")
        (self.main / "b.txt").unlink()
        self.write(self.main, "new.txt", "new\n")
        self.write(self.main, ".env", "SECRET=1\n")
        self.write(self.main, "ignored/notes.md", "notes\n")
        self.ws = self.main / ".claude" / "worktrees" / "feature"

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, root, rel, text, mtime=None):
        p = Path(root, rel)
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text)
        if mtime is not None:
            os.utime(p, (mtime, mtime))

    def read(self, root, rel):
        return Path(root, rel).read_text()

    def run_ws(self, *args, cwd=None, env=None, expect=0):
        r = subprocess.run([sys.executable, str(WS), *args], cwd=cwd or self.main, capture_output=True, text=True,
                           env={**os.environ, **(env or {})})
        self.assertEqual(expect, r.returncode, r.stdout + r.stderr)
        return r.stdout + r.stderr

    def new(self):
        self.run_ws("new")

    def test_new_copies_commit_uncommitted_and_ignored_files(self):
        out = self.run_ws("new")
        self.assertIn(str(self.ws), out)
        self.assertEqual("a user\n", self.read(self.ws, "a.txt"))
        self.assertFalse((self.ws / "b.txt").exists())
        self.assertEqual("new\n", self.read(self.ws, "new.txt"))
        self.assertEqual("SECRET=1\n", self.read(self.ws, ".env"))
        self.assertEqual("notes\n", self.read(self.ws, "ignored/notes.md"))
        self.assertTrue(os.access(self.ws / "run.sh", os.X_OK))
        self.assertEqual(self.base_head, sh(self.ws, "git", "rev-parse", "HEAD").strip())
        self.assertEqual("", sh(self.ws, "git", "branch", "--show-current").strip())
        self.assertEqual(sh(self.main, "git", "status", "--porcelain"), sh(self.ws, "git", "status", "--porcelain"))
        self.assertNotIn(".claude", sh(self.main, "git", "status", "--porcelain"))
        self.assertIn("phase=working", self.run_ws("list"))

    def test_first_new_with_large_ignored_entry_asks_for_excludes(self):
        self.write(self.main, "big/blob", "x" * 200)
        out = self.run_ws("new", env={"WS_BIG_BYTES": "100"}, expect=3)
        self.assertIn("big", out)
        self.assertFalse(self.ws.exists())
        self.run_ws("configure", "--exclude", "big/")
        self.run_ws("new", env={"WS_BIG_BYTES": "100"})
        self.assertFalse((self.ws / "big").exists())
        self.assertTrue((self.ws / "ignored/notes.md").exists())

    def test_review_moves_agent_changes_to_main(self):
        self.new()
        self.write(self.ws, "a.txt", "a agent\n")
        self.write(self.ws, "d.txt", "d\n")
        (self.ws / "sub/c.txt").unlink()
        (self.ws / "sub").rmdir()
        os.symlink("a.txt", self.ws / "link")
        self.write(self.ws, "tool.sh", "#!/bin/sh\n")
        os.chmod(self.ws / "tool.sh", 0o755)
        out = self.run_ws("review", cwd=self.ws)
        self.assertIn("M a.txt", out)
        self.assertIn("A d.txt", out)
        self.assertIn("D sub/c.txt", out)
        self.assertEqual("a agent\n", self.read(self.main, "a.txt"))
        self.assertEqual("d\n", self.read(self.main, "d.txt"))
        self.assertFalse((self.main / "sub").exists())
        self.assertEqual("a.txt", os.readlink(self.main / "link"))
        self.assertTrue(os.access(self.main / "tool.sh", os.X_OK))
        self.assertTrue((self.main / ".git").is_dir())
        self.assertIn("phase=review", self.run_ws("list"))

    def test_rework_moves_user_review_edits_to_workspace(self):
        self.new()
        self.write(self.ws, "a.txt", "a agent\n")
        self.run_ws("review", cwd=self.ws)
        self.write(self.main, "a.txt", "a agent, fixed by user\n")
        self.write(self.main, "REVIEW.md", "rename foo\n")
        out = self.run_ws("rework", cwd=self.ws)
        self.assertIn("main → workspace (2)", out)
        self.assertEqual("a agent, fixed by user\n", self.read(self.ws, "a.txt"))
        self.assertEqual("rename foo\n", self.read(self.ws, "REVIEW.md"))
        self.assertIn("phase=working", self.run_ws("list"))

    def test_sync_moves_user_edits_to_workspace_and_ends_in_working(self):
        self.new()
        self.write(self.ws, "a.txt", "a agent\n")
        self.run_ws("review", cwd=self.ws)
        self.write(self.main, "e.txt", "e user\n")
        out = self.run_ws("sync", cwd=self.ws)
        self.assertIn("main → workspace (1):\n  A e.txt", out)
        self.assertEqual("e user\n", self.read(self.ws, "e.txt"))
        self.assertIn("phase=working", self.run_ws("list"))

    def test_sync_stops_on_conflict_and_on_a_different_branch(self):
        self.new()
        self.write(self.ws, "a.txt", "agent\n")
        self.write(self.main, "a.txt", "user\n")
        self.write(self.main, "e.txt", "e user\n")
        self.assertIn("a.txt", self.run_ws("sync", cwd=self.ws, expect=2))
        self.assertEqual("agent\n", self.read(self.ws, "a.txt"))
        self.assertFalse((self.ws / "e.txt").exists())
        sh(self.main, "git", "switch", "-q", "-c", "other")
        self.assertIn("Switch back", self.run_ws("sync", cwd=self.ws, expect=1))
        self.assertFalse((self.ws / "e.txt").exists())

    def test_switch_moves_changes_both_ways_and_ends_in_working(self):
        self.new()
        self.run_ws("review", cwd=self.ws)
        self.write(self.ws, "d.txt", "d agent\n")
        self.write(self.main, "e.txt", "e user\n")
        out = self.run_ws("switch", "--name", "feature")
        self.assertIn("workspace → main (1):\n  A d.txt", out)
        self.assertIn("main → workspace (1):\n  A e.txt", out)
        self.assertEqual("d agent\n", self.read(self.main, "d.txt"))
        self.assertEqual("e user\n", self.read(self.ws, "e.txt"))
        self.assertIn("phase=working", self.run_ws("list"))

    def test_conflict_stops_without_changes_and_passes_when_both_sides_match(self):
        self.new()
        self.write(self.ws, "a.txt", "agent\n")
        self.write(self.ws, "d.txt", "d\n")
        self.write(self.main, "a.txt", "user\n")
        out = self.run_ws("review", cwd=self.ws, expect=2)
        self.assertIn("a.txt", out)
        self.assertEqual("user\n", self.read(self.main, "a.txt"))
        self.assertFalse((self.main / "d.txt").exists())
        self.write(self.main, "a.txt", "merged\n")
        self.write(self.ws, "a.txt", "merged\n")
        self.run_ws("review", cwd=self.ws)
        self.assertEqual("d\n", self.read(self.main, "d.txt"))

    def test_same_change_on_both_sides_is_not_a_conflict(self):
        self.new()
        self.write(self.ws, "a.txt", "same\n")
        self.write(self.main, "a.txt", "same\n")
        self.run_ws("review", cwd=self.ws)

    def test_revert_to_commit_content_moves_too(self):
        self.new()
        self.write(self.ws, "a.txt", "a\n")
        self.write(self.ws, "b.txt", "b\n")
        self.run_ws("review", cwd=self.ws)
        self.assertEqual("a\n", self.read(self.main, "a.txt"))
        self.assertEqual("b\n", self.read(self.main, "b.txt"))

    def test_ignored_files_newer_copy_wins_and_nothing_is_deleted(self):
        self.new()
        now = time.time()
        self.write(self.ws, "ignored/notes.md", "agent notes\n", mtime=now + 10)
        self.write(self.main, ".env", "SECRET=2\n", mtime=now + 20)
        self.write(self.ws, ".env", "SECRET=old\n", mtime=now + 5)
        self.write(self.ws, "ignored/new.md", "new\n")
        out = self.run_ws("review", cwd=self.ws)
        self.assertIn("ignored files workspace → main: ignored (2)", out)
        self.assertEqual("agent notes\n", self.read(self.main, "ignored/notes.md"))
        self.assertEqual("new\n", self.read(self.main, "ignored/new.md"))
        self.assertEqual("SECRET=2\n", self.read(self.ws, ".env"))
        (self.ws / "ignored/new.md").unlink()
        self.run_ws("rework", cwd=self.ws)
        self.assertEqual("new\n", self.read(self.ws, "ignored/new.md"))

    def test_user_commit_in_main_moves_workspace_head(self):
        self.new()
        self.write(self.ws, "a.txt", "a agent\n")
        self.run_ws("review", cwd=self.ws)
        sh(self.main, "git", "add", "-A")
        sh(self.main, "git", "commit", "-qm", "reviewed")
        self.write(self.main, "a.txt", "a agent v2\n")
        self.run_ws("rework", cwd=self.ws)
        self.assertEqual(sh(self.main, "git", "rev-parse", "HEAD"), sh(self.ws, "git", "rev-parse", "HEAD"))
        self.assertEqual(" M a.txt\n", sh(self.ws, "git", "status", "--porcelain"))
        self.assertEqual("a agent v2\n", self.read(self.ws, "a.txt"))
        self.write(self.ws, "a.txt", "a agent v3\n")
        self.run_ws("review", cwd=self.ws)
        self.assertEqual("a agent v3\n", self.read(self.main, "a.txt"))

    def test_commit_in_workspace_stops_handoff(self):
        self.new()
        sh(self.ws, "git", "add", "-A")
        sh(self.ws, "git", "commit", "-qm", "agent")
        self.assertIn("commits", self.run_ws("review", cwd=self.ws, expect=1))

    def test_branch_switch_in_main_stops_handoff(self):
        self.new()
        sh(self.main, "git", "switch", "-q", "-c", "other")
        self.assertIn("Switch back", self.run_ws("review", cwd=self.ws, expect=1))

    def test_switch_with_main_on_a_different_branch_skips_handoff_and_ends_in_working(self):
        self.new()
        self.run_ws("review", cwd=self.ws)
        self.write(self.ws, "d.txt", "d agent\n")
        sh(self.main, "git", "switch", "-q", "-c", "other")
        self.write(self.main, "e.txt", "e user\n")
        out = self.run_ws("switch", "--name", "feature")
        self.assertIn("no handoff", out)
        self.assertIn(f"  workspace:   {self.ws}\n", out)
        self.assertFalse((self.main / "d.txt").exists())
        self.assertFalse((self.ws / "e.txt").exists())
        self.assertIn("phase=working", self.run_ws("list"))

    def test_list_shows_main_branch_and_workspaces(self):
        self.assertIn("no workspace", self.run_ws("list"))
        self.new()
        out = self.run_ws("list", cwd=self.ws)
        self.assertIn(f"main folder: {self.main}, branch: feature\n", out)
        self.assertIn(f"  feature: phase=working branch=feature path={self.ws} (current folder)\n", out)
        self.assertIn("phase=working", self.run_ws("status"))

    def test_command_without_name_asks_to_choose_even_one_workspace_and_changes_nothing(self):
        self.new()
        self.write(self.ws, "d.txt", "d\n")
        for cmd in ("switch", "close"):
            out = self.run_ws(cmd, expect=4)
            self.assertIn("CHOOSE", out)
            self.assertIn(f"  feature: phase=working branch=feature path={self.ws}\n", out)
        out = self.run_ws("close", cwd=self.ws, expect=4)
        self.assertIn(f"  feature: phase=working branch=feature path={self.ws} (current folder)\n", out)
        self.assertTrue(self.ws.is_dir())
        self.assertFalse((self.main / "d.txt").exists())
        self.assertIn("phase=working", self.run_ws("list"))

    def test_review_rework_and_sync_run_only_in_a_workspace(self):
        self.new()
        self.write(self.ws, "d.txt", "d\n")
        self.write(self.main, "e.txt", "e user\n")
        for cmd in ("review", "rework", "sync"):
            self.assertIn("not in a workspace", self.run_ws(cmd, expect=1))
        self.assertFalse((self.main / "d.txt").exists())
        self.assertFalse((self.ws / "e.txt").exists())
        self.assertIn("phase=working", self.run_ws("list"))

    def test_handoff_without_name_inside_a_workspace_uses_it(self):
        self.new()
        self.run_ws("create", "--name", "other")
        self.write(self.ws, "d.txt", "d\n")
        self.assertIn("workspace 'feature' phase: review", self.run_ws("review", cwd=self.ws / "sub"))
        self.assertEqual("d\n", self.read(self.main, "d.txt"))
        self.write(self.main, "e.txt", "e user\n")
        self.assertIn("workspace 'feature' phase: working", self.run_ws("rework", cwd=self.ws))
        self.assertEqual("e user\n", self.read(self.ws, "e.txt"))
        self.assertIn("workspace 'feature' phase: working", self.run_ws("switch", cwd=self.ws))

    def test_choice_lists_current_folder_first_then_current_branch(self):
        self.new()
        self.run_ws("create", "--name", "other")
        other = self.main / ".claude" / "worktrees" / "other"
        out = self.run_ws("close", cwd=other, expect=4)
        self.assertLess(out.index(f"  other: phase=working branch=feature path={other} (current folder)\n"),
                        out.index(f"  feature: phase=working branch=feature path={self.ws}\n"))
        self.assertIn("workspace 'other' phase: working", self.run_ws("switch", "--name", "other", cwd=self.ws))
        self.assertIn("workspace 'other' phase: review", self.run_ws("review", cwd=other))

    def test_choice_has_only_open_workspaces_and_a_handoff_only_the_current_branch(self):
        self.new()
        sh(self.main, "git", "switch", "-q", "-c", "other")
        self.run_ws("new", "--name", "other")
        other = self.main / ".claude" / "worktrees" / "other"
        self.assertIn("workspace 'other' phase: review", self.run_ws("review", cwd=other))
        out = self.run_ws("switch", expect=4)
        self.assertLess(out.index("  other: "), out.index("  feature: "))
        self.assertNotIn("  feature: ", self.run_ws("close", expect=4))
        state = self.main / ".git" / "claude-workspaces" / "other" / "state.json"
        state.write_text(json.dumps({**json.loads(state.read_text()), "phase": "closed"}))
        self.assertNotIn("  other: ", self.run_ws("switch", expect=4))
        self.assertIn("no open workspace for branch 'other'", self.run_ws("close", expect=1))

    def test_close_keeps_changes_in_branch_and_removes_workspace(self):
        self.new()
        self.write(self.ws, "d.txt", "d\n")
        self.assertIn("inside the workspace", self.run_ws("close", "--name", "feature", cwd=self.ws, expect=1))
        self.run_ws("close", "--name", "feature")
        self.assertFalse(self.ws.exists())
        self.assertEqual("d\n", self.read(self.main, "d.txt"))
        self.assertEqual("a user\n", self.read(self.main, "a.txt"))
        self.assertEqual(1, len(sh(self.main, "git", "worktree", "list").splitlines()))
        self.assertIn("no workspace", self.run_ws("list"))
        self.assertEqual("feature", sh(self.main, "git", "branch", "--show-current").strip())

if __name__ == "__main__":
    unittest.main()
