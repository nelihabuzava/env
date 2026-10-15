---
name: workspace
description: Workspace — a git worktree copy of the current branch where the agent works apart from the user's main folder; work moves between the two folders by handoffs, without commits. Commands: new (or create), list, switch, review, rework, close, help. Only the user starts it, with /workspace.
disable-model-invocation: true
---

# Workspace

A workspace is a git worktree at `.claude/worktrees/<name>` in the main folder. It starts as a full copy of the main folder: the current commit, the uncommitted changes, and the files that git ignores. At each **handoff**, a script syncs the two folders, and the session moves to the folder that owns the work:

| Phase | Who works | Session folder |
|---|---|---|
| `working` | the agent | workspace |
| `review` | the user: reads the diff in the IDE, edits | main folder |

`scripts/ws.py` does all file and git operations. Run it from inside the repository:
`python3 <skill-dir>/scripts/ws.py <command> [--name <name>]`, where `<skill-dir>` is the base directory of this skill.

`switch`, `review`, `rework` and `close` use an existing workspace, and they are dangerous: a handoff overwrites files, and `close` removes the workspace. Because of this, the user always selects the workspace from a list: also when only one workspace fits, and also when the session is in a workspace. Without `--name`, these commands change nothing: the script lists the workspaces that fit and stops with exit code 4. Then go to [Choose a workspace](#choose-a-workspace). Give `--name` only the name that the user selected for this command.

## Who runs this skill

Only the main session runs this skill, and only when the user types `/workspace`. A subagent must not run this skill or `scripts/ws.py`: the skill moves the session folder, and only the user decides which workspace to change. If the task of a subagent needs a workspace command, stop and tell this to the main session.

## Choose the command

Use the command that the user names. When the user names no command, run `list` and toggle. Use the open workspaces of the main folder branch from the `list` output:

- no workspace → `new`
- one or more workspaces → [choose a workspace](#choose-a-workspace), also when only one fits. Then use the phase of the selected workspace:
  - phase `working` → `review`
  - phase `review` → `rework`

  In each option `description`, also show the command, for example `working · feature → review`.

## help

Show this list to the user, in the user's language. Run no command.

| Command | What it does |
|---|---|
| `/workspace list` | Shows the workspaces: name, phase, branch and path. |
| `/workspace new [name]`<br>`/workspace create [name]` | Creates a workspace from the current branch, with the uncommitted changes and the ignored files. The session moves to the workspace. |
| `/workspace switch [name]` | The session moves to the folder of an existing workspace that owns the work: the workspace in phase `working`, the main folder in phase `review`. No handoff, no file changes. |
| `/workspace review` | The agent's changes go to the main folder, uncommitted. The session moves to the main folder. |
| `/workspace rework [task]` | The user's review edits go to the workspace. The agent continues there. |
| `/workspace close [name]` | Last handoff, then the workspace is removed. The changes stay uncommitted in the current branch. |
| `/workspace` | Toggle: `new` → `review` → `rework` → `review` … |
| `/workspace help` | This list. |

A file that changed on both sides is a conflict: the handoff stops and changes nothing. For ignored files, the newer copy wins.

`switch`, `review`, `rework`, `close` and the toggle use an existing workspace. Claude always shows the list of workspaces to select from, also when only one fits, with a search by name and a `Cancel` option. Nothing changes before you select a workspace. A name after `switch` or `close` only filters the list.

## list

1. Run `list`. The first line shows the main folder and its branch.
2. Show the user a table: name, phase, branch, path. Mark the workspace of the session folder (`current folder`).

## Choose a workspace

Exit code 4: the command has no `--name`, and nothing changed. The output lists the open workspaces that fit: the workspace of the session folder (`current folder`) first, then the workspaces of the main folder branch. For a handoff (`review`, `rework`, `close`), the list has only the workspaces of the main folder branch, because a handoff stops on a different branch.

Always ask the user, also when the list has only one workspace. Do not take the name from the session folder, from an earlier command or from the conversation: a wrong workspace can lose the work of the user. Do not ask the user to type the name: names are long, and the user must not have to remember them.

If the user typed a name or a part of it after `switch` or `close` (`/workspace close api`), keep only the workspaces of the list whose name contains this text, case-insensitive. No match: tell the user, then use the full list. The text after `rework` is a task, not a name.

Call `AskUserQuestion`, in the user's language:

- `question`: the command as a question, for example "Which workspace to close?". For `close`, add: "The workspace folder will be removed." If the list has more than 3 workspaces, add: "Shown 3 of N. To find a different one, type a part of its name in Other."
- `options`: the first 3 workspaces of the list, then `Cancel` as the last option. `label` is the name. `description` is `<phase> · <branch>`, plus `current folder` if the output marks it.

Then:

- The user selects a workspace: run the same command again with `--name <name>`.
- The user selects `Cancel` or rejects the question: stop. Change nothing.
- The user types text in Other: find the workspaces of the list whose name contains the text, case-insensitive. Ask again with only the matches, also when only one matches. No match: tell the user, then ask again with the full list.

## new

`create` is the same command as `new`.

1. Run `new`. The default name is the current branch name; `--name` sets a different one.
2. Exit code 3 means the first workspace in this repository, and some ignored entries are large or unreadable. Show the list to the user and ask which entries to skip. Data and log folders of running services (database files) are good candidates: a copy is slow and is not consistent. Save the answer with `configure --exclude <path> ...` (without `--exclude`, `new` copies all), then run `new` again.
3. Call `EnterWorktree` with `path` = the workspace path from the script output.
4. Tell the user the workspace path and what the script copied. Then do the user's task in the workspace.

## switch

Use `switch` when the session is not in the folder that owns the work: a new session, or a session in a different workspace.

1. Run `switch`. It lists the open workspaces of all branches. [Choose a workspace](#choose-a-workspace), then run `switch --name <name>`.
2. Move the session to the `session folder` from the script output. If the session is already in the session folder, go to step 3.
   - phase `working` (the workspace): call `EnterWorktree` with `path` = the session folder. This also works from a different workspace.
   - phase `review` (the main folder): if the session is in a workspace, call `ExitWorktree` with `action: "keep"`.
3. Tell the user the workspace name, the phase and the session folder. In phase `review`, also tell the user: `/workspace rework` gives the work back to the agent.

## review

1. Run `review`. [Choose a workspace](#choose-a-workspace), then run `review --name <name>`.
2. If the session is in a workspace, call `ExitWorktree` with `action: "keep"`.
3. Show the user the `workspace → main` list: the files that the agent changed. The changes are uncommitted in the current branch, so the IDE shows them as the diff. Stop and wait for the user.

## rework

1. Run `rework`. [Choose a workspace](#choose-a-workspace), then run `rework --name <name>`.
2. Call `EnterWorktree` with `path` = the workspace path.
3. The `main → workspace` list shows the files that the user changed during review. Read them: they can contain fixes or review notes. Then do what the user asks.

## close

1. Run `close`. [Choose a workspace](#choose-a-workspace).
2. If the session is in the selected workspace (`.claude/worktrees/<name>`), call `ExitWorktree` with `action: "keep"`.
3. Run `close --name <name>`. It does a last handoff and removes the workspace.
4. Tell the user: all changes are uncommitted in the current branch.

## Sync rules

- Files that git sees (tracked and untracked): a file that changed on one side since the last handoff goes to the other side. Deletions go too.
- A file that changed on both sides, with different content, is a **conflict**. The script stops with exit code 2 and changes nothing.
- Files that git ignores: the newer copy wins. The script deletes no ignored file.
- The user can commit in the main folder; the workspace HEAD follows that commit. The workspace itself has no commits: keep the agent's work uncommitted. If the workspace has commits, the script stops.
- The main folder stays on the branch where the workspace started. On a different branch, the script stops.

## Conflicts

For each conflict path, show the user `diff -u <main>/<path> <workspace>/<path>`, and ask which version to keep or how to merge the two. Write the result to both folders, so that the file is the same on both sides. Then run the same command again.

## Work in the workspace

- Run checks and tests from the workspace folder, so that they test the workspace files.
- Shared services (a docker stack, a dev server, a database) belong to the main folder. Start, stop and rebuild them only from the main folder: from the workspace, they bind to the workspace paths.
- Some tools take a name from the folder name, for example the docker compose project name. In the workspace, that name is the workspace name. If a check fails for this reason, tell the user: the repository must set the name explicitly (for docker compose, `COMPOSE_PROJECT_NAME` in `.env`).
- If the session started inside the workspace folder, `ExitWorktree` cannot leave it. Tell the user to continue in a session that started in the main folder.
