#!/bin/bash
# Exit if not inside tmux
[ -z "$TMUX" ] && exit 0

# Only clear if this window is still flagged as waiting
name=$(tmux display-message -p -t "$TMUX_PANE" '#{window_name}')
if [ "$name" = "⚠️ Claude-Wait" ] || [ "$name" = "✅ Claude-Done" ] || [ "$name" = "❌ Claude-Error" ] || [[ "$name" == *Claude-Working ]]; then
  tmux set-window-option -t "$TMUX_PANE" automatic-rename on
  tmux rename-window -t "$TMUX_PANE" "$(tmux display-message -p -t "$TMUX_PANE" -F '#{pane_current_command}')"
fi
