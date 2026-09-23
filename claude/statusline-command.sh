#!/usr/bin/env bash
# Claude Code status line.
# It shows usage bars, context bar, and git change counts.
# All parts use color.

input=$(cat)

# Colors for the bars and labels.
RESET=$'\033[0m'
BOLD=$'\033[1m'
GREEN=$'\033[32m'
YELLOW=$'\033[33m'
RED=$'\033[31m'
CYAN=$'\033[36m'
BLUE=$'\033[34m'
GRAY=$'\033[37m'
MAGENTA=$'\033[35m'

# Color for the progress bars only (separate from the git count colors above).
BAR_COLOR=$'\033[38;5;244m'

# draw_bar makes one small bar for a percent value.
# The bar uses bold block characters, so it looks bold and full inside the brackets.
# The bar always shows gray.
draw_bar() {
  local pct="$1"
  local width=8
  local whole=${pct%.*}
  [ -z "$whole" ] && whole=0
  local filled=$(( (whole * width + 50) / 100 ))
  [ "$filled" -lt 0 ] && filled=0
  [ "$filled" -gt "$width" ] && filled=$width
  local empty=$(( width - filled ))
  local bar=""
  local i
  for ((i = 0; i < filled; i++)); do bar+="█"; done
  for ((i = 0; i < empty; i++)); do bar+="░"; done
  printf "%s[%s%s%s]%s %d%%" "$BAR_COLOR" "$BOLD" "$bar" "$RESET$BAR_COLOR" "$RESET" "$whole"
}

segments=()

# Usage bar: current 5-hour session limit.
# rate_limits is absent until the first API response, so show a
# placeholder instead of hiding the segment.
five_hour=$(jq -r '.rate_limits.five_hour.used_percentage // empty' <<<"$input")
if [ -n "$five_hour" ]; then
  segments+=("${BOLD}${CYAN}Session${RESET} $(draw_bar "$five_hour")")
else
  segments+=("${BOLD}${CYAN}Session${RESET} ${GRAY}--${RESET}")
fi

# Usage bar: current 7-day weekly limit.
seven_day=$(jq -r '.rate_limits.seven_day.used_percentage // empty' <<<"$input")
if [ -n "$seven_day" ]; then
  segments+=("${BOLD}${CYAN}Week${RESET} $(draw_bar "$seven_day")")
else
  segments+=("${BOLD}${CYAN}Week${RESET} ${GRAY}--${RESET}")
fi

# Usage bar: Fable plan / gateway spend limit.
spend=$(jq -r '.rate_limits.spend_limit.used_percentage // empty' <<<"$input")
if [ -n "$spend" ]; then
  segments+=("${BOLD}${CYAN}Fable${RESET} $(draw_bar "$spend")")
fi

# Context bar: how much of the context window is used.
# used_percentage is null until the first message, so fall back to
# total_input_tokens / context_window_size (0% before any tokens are used).
ctx=$(jq -r '.context_window.used_percentage // empty' <<<"$input")
if [ -z "$ctx" ]; then
  ctx=$(jq -r 'if (.context_window.context_window_size // 0) > 0 then ((.context_window.total_input_tokens // 0) / .context_window.context_window_size * 100) else empty end' <<<"$input")
fi
if [ -n "$ctx" ]; then
  segments+=("${BOLD}${BLUE}Ctx${RESET} $(draw_bar "$ctx")")
else
  segments+=("${BOLD}${BLUE}Ctx${RESET} ${GRAY}--${RESET}")
fi

# Git branch, plus counts: added files, changed files, removed files.
cwd=$(jq -r '.workspace.current_dir // .cwd' <<<"$input")
if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
  [ -z "$branch" ] && branch=$(git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
  [ -n "$branch" ] && segments+=("${BOLD}${MAGENTA}${branch}${RESET}")

  added=0
  changed=0
  removed=0
  while IFS= read -r line; do
    code=${line:0:2}
    case "$code" in
      "??"|"A "|" A"|"AM"|"AD") added=$((added + 1)) ;;
      "D "|" D") removed=$((removed + 1)) ;;
      *) changed=$((changed + 1)) ;;
    esac
  done < <(git -C "$cwd" --no-optional-locks status --porcelain=v1 2>/dev/null)
  segments+=("${GREEN}+${added}${RESET} ${YELLOW}~${changed}${RESET} ${RED}-${removed}${RESET}")
fi

# Join all parts with a gray separator.
out=""
for s in "${segments[@]}"; do
  if [ -z "$out" ]; then
    out="$s"
  else
    out="$out ${GRAY}|${RESET} $s"
  fi
done

printf "%s\n" "$out"
