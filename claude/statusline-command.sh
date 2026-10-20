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
# fmt_tokens turns a token count into a short text (for example 45.2k or 1M).
fmt_tokens() {
  awk -v n="$1" 'BEGIN {
    if (n >= 1000000) { s = sprintf("%.1f", n / 1000000); sub(/\.0$/, "", s); print s "M" }
    else if (n >= 1000) { s = sprintf("%.1f", n / 1000); sub(/\.0$/, "", s); print s "k" }
    else print n + 0
  }'
}
if [ -n "$ctx" ]; then
  # total_input_tokens is the sum for all of the session, not the context size.
  # The context size is the input tokens of the last API call (current_usage).
  ctx_used=$(jq -r '.context_window.current_usage as $u | if $u then (($u.input_tokens // 0) + ($u.cache_creation_input_tokens // 0) + ($u.cache_read_input_tokens // 0)) else 0 end' <<<"$input")
  ctx_size=$(jq -r '.context_window.context_window_size // 0' <<<"$input")
  ctx_bar=$(draw_bar "$ctx")
  ctx_bar=${ctx_bar% *}
  ctx_text="$(fmt_tokens "$ctx_used")"
  [ "$ctx_size" -gt 0 ] 2>/dev/null && ctx_text="$ctx_text/$(fmt_tokens "$ctx_size")"
  ctx_segment="${BOLD}${BLUE}Ctx${RESET} ${ctx_bar} ${ctx_text}"
else
  ctx_segment="${BOLD}${BLUE}Ctx${RESET} ${GRAY}--${RESET}"
fi
# Put Ctx first, before Session and Week.
segments=("$ctx_segment" "${segments[@]}")

# Git branch, plus counts: added files, changed files, removed files.
git_line=""
ws_text=""
cwd=$(jq -r '.workspace.current_dir // .cwd' <<<"$input")
if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
  [ -z "$branch" ] && branch=$(git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)

  # Workspace skill: state files are in <git-common-dir>/claude-workspaces/<name>/state.json.
  # If the session folder is inside a workspace, show its name and phase.
  # The workspace HEAD is detached, so show the workspace branch from state.json, not the commit hash.
  # If not, show open (not closed) workspace names, or "N workspaces" when there are 4 or more.
  common=$(git -C "$cwd" --no-optional-locks rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
  ws_total=0
  ws_names=()
  if [ -n "$common" ] && compgen -G "$common/claude-workspaces/*/state.json" >/dev/null; then
    while IFS=$'\t' read -r ws_name ws_phase ws_path ws_branch; do
      if [[ "$cwd/" == "$ws_path/"* ]]; then
        ws_text="${BOLD}${CYAN}WS:${RESET} ${BOLD}${ws_name}${RESET} ${YELLOW}(${ws_phase})${RESET}"
        branch=$ws_branch
        break
      fi
      if [ "$ws_phase" != "closed" ]; then
        ws_total=$((ws_total + 1))
        ws_names+=("$ws_name")
      fi
    done < <(jq -r '[.name, .phase, .workspace, .branch] | @tsv' "$common"/claude-workspaces/*/state.json 2>/dev/null)
  fi
  if [ -z "$ws_text" ]; then
    if [ "$ws_total" -eq 0 ]; then
      ws_list="${GRAY}--${RESET}"
    elif [ "$ws_total" -ge 4 ]; then
      ws_list="${ws_total} workspaces"
    else
      ws_list=$(IFS=,; echo "${ws_names[*]}")
      ws_list=${ws_list//,/, }
    fi
    ws_text="${BOLD}${CYAN}WS:${RESET} ${ws_list}"
  fi

  [ -n "$branch" ] && git_line="${BOLD}${MAGENTA}${branch}${RESET}"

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
  counts="${GREEN}+${added}${RESET} ${YELLOW}~${changed}${RESET} ${RED}-${removed}${RESET}"
  if [ -n "$git_line" ]; then
    git_line="$git_line ${GRAY}|${RESET} $counts"
  else
    git_line="$counts"
  fi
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
if [ -n "$git_line" ]; then
  printf "%s\n" "$git_line"
fi
# Workspace is on its own line.
if [ -n "$ws_text" ]; then
  printf "%s\n" "$ws_text"
fi
