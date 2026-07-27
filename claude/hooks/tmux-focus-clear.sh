#!/bin/bash
# $1: pane id from tmux hook (#{pane_id}) — do NOT rely on $TMUX_PANE here.
# This script runs via `run-shell` in the tmux server's own context, not the
# focused pane's shell, so $TMUX_PANE would be stale/unset and could act on
# the wrong pane (seen as one Claude tab's status bleeding into another's).
pane="$1"
[ -z "$pane" ] && exit 0

# Only clear if this window is still flagged as waiting
name=$(tmux display-message -p -t "$pane" '#{window_name}')
if [ "$name" = "⚠️ Claude-Wait" ] || [ "$name" = "✅ Claude-Done" ] || [ "$name" = "❌ Claude-Error" ] || [[ "$name" == *Claude-Working ]]; then
  tmux set-window-option -t "$pane" automatic-rename on
  tmux rename-window -t "$pane" "$(tmux display-message -p -t "$pane" -F '#{pane_current_command}')"
fi
