#!/bin/bash
# Exit if not inside tmux
[ -z "$TMUX" ] && exit 0

source ~/.claude/hooks/tmux-kill-spinner.sh
kill_spinner

# Flag window as errored — cleared on next focus-in by tmux-focus-clear.sh
tmux rename-window -t "$TMUX_PANE" "❌ Claude-Error"
