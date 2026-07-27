#!/bin/bash
# Sourced by other hooks. Kills this pane's spinner loop, if running.
kill_spinner() {
  local pidfile="/tmp/claude-tmux-spinner-${TMUX_PANE//%/}.pid"
  [ -f "$pidfile" ] || return 0
  local pid
  pid="$(cat "$pidfile")"
  rm -f "$pidfile"
  [ -n "$pid" ] || return 0

  # Block until it's actually dead — otherwise a rename-window call already
  # in flight can land after ours and leave a stale spinner frame stuck forever.
  kill "$pid" 2>/dev/null
  for _ in $(seq 1 20); do
    kill -0 "$pid" 2>/dev/null || return 0
    sleep 0.05
  done
  kill -9 "$pid" 2>/dev/null
}
