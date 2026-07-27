#!/bin/bash
# Exit if not inside tmux
[ -z "$TMUX" ] && exit 0

echo "$(date +%T) fired pid=$$ TMUX_PANE=$TMUX_PANE" >> /tmp/tmux-notify-debug.log

source ~/.claude/hooks/tmux-kill-spinner.sh
kill_spinner

# Extract state or message from Claude Code hook JSON input (timeout guards against stdin not piped)
read -r -t 2 input
echo "$(date +%T) pid=$$ read_rc=$? input=[$input]" >> /tmp/tmux-notify-debug.log
message=$(echo "$input" | jq -r '.message // "Claude Code"')

# Set window name or flag to alert your tab line — target this pane's window only
tmux rename-window -t "$TMUX_PANE" "⚠️ Claude-Wait"
echo "$(date +%T) pid=$$ rename_rc=$?" >> /tmp/tmux-notify-debug.log

# Optional: send native alert sequence explicitly directed to the TTY
printf '\033Ptmux;\033\033]9;%s\007\033\\' "$message" > /dev/tty 2>>/tmp/tmux-notify-debug.log
