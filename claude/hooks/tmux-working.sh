#!/bin/bash
# Exit if not inside tmux
[ -z "$TMUX" ] && exit 0

source ~/.claude/hooks/tmux-kill-spinner.sh
kill_spinner

pidfile="/tmp/claude-tmux-spinner-${TMUX_PANE//%/}.pid"

(
  frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
  i=0
  while true; do
    frame="${frames:i:1}"
    tmux rename-window -t "$TMUX_PANE" "$frame Claude-Working" 2>/dev/null || exit 0
    i=$(( (i + 1) % ${#frames} ))
    sleep 0.4
  done
) < /dev/null > /dev/null 2>&1 &
disown
echo $! > "$pidfile"
