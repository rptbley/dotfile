#!/bin/sh
# Claude Code status line — multi-line layout

input=$(cat)

user=$(whoami)
dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd')
dir=$(echo "$dir" | sed "s|^$HOME|~|")

model=$(echo "$input" | jq -r '.model.display_name // "Claude"')

ctx_used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

git_branch=""
if git -C "$(echo "$input" | jq -r '.workspace.current_dir // .cwd')" \
       --no-optional-locks rev-parse --is-inside-work-tree 2>/dev/null | grep -q true; then
  git_branch=$(git -C "$(echo "$input" | jq -r '.workspace.current_dir // .cwd')" \
                   --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
fi

# ANSI colors
RESET="\033[0m"
BOLD="\033[1m"
CYAN="\033[36m"
GREEN="\033[32m"
YELLOW="\033[33m"
MAGENTA="\033[35m"
BLUE="\033[34m"
RED="\033[31m"
DIM="\033[2m"

# Build a percentage bar (20 chars wide)
make_bar() {
  pct="$1"
  width=20
  filled=$(( pct * width / 100 ))
  empty=$(( width - filled ))
  bar=""
  i=0
  while [ $i -lt $filled ]; do bar="${bar}█"; i=$(( i + 1 )); done
  i=0
  while [ $i -lt $empty ]; do bar="${bar}░"; i=$(( i + 1 )); done
  printf "%s" "$bar"
}

# Pick color based on percentage
pct_color() {
  pct="$1"
  if [ "$pct" -ge 80 ]; then
    printf "%s" "$RED"
  elif [ "$pct" -ge 50 ]; then
    printf "%s" "$YELLOW"
  else
    printf "%s" "$GREEN"
  fi
}

# Line 1: user, directory, git branch
line1="$(printf "${CYAN}${BOLD}%s${RESET}" "$user")"
line1="${line1}$(printf "  ${BLUE}%s${RESET}" "$dir")"
if [ -n "$git_branch" ]; then
  line1="${line1}$(printf "  ${GREEN} %s${RESET}" "$git_branch")"
fi

# Line 2: model
line2="$(printf "${MAGENTA}${BOLD}[%s]${RESET}" "$model")"

# Line 3: context window usage
if [ -n "$ctx_used" ]; then
  ctx_int=$(printf "%.0f" "$ctx_used")
  color=$(pct_color "$ctx_int")
  bar=$(make_bar "$ctx_int")
  line3="$(printf "${DIM}ctx   ${RESET}${color}%s${RESET}  %s%%" "$bar" "$ctx_int")"
else
  line3="$(printf "${DIM}ctx   ${RESET}${DIM}--${RESET}")"
fi

# Line 4: 5-hour rate limit
if [ -n "$five_hour" ]; then
  fh_int=$(printf "%.0f" "$five_hour")
  color=$(pct_color "$fh_int")
  bar=$(make_bar "$fh_int")
  line4="$(printf "${DIM}5h    ${RESET}${color}%s${RESET}  %s%%" "$bar" "$fh_int")"
else
  line4="$(printf "${DIM}5h    ${RESET}${DIM}--${RESET}")"
fi

# Line 5: 7-day rate limit
if [ -n "$seven_day" ]; then
  sd_int=$(printf "%.0f" "$seven_day")
  color=$(pct_color "$sd_int")
  bar=$(make_bar "$sd_int")
  line5="$(printf "${DIM}7d    ${RESET}${color}%s${RESET}  %s%%" "$bar" "$sd_int")"
else
  line5="$(printf "${DIM}7d    ${RESET}${DIM}--${RESET}")"
fi

printf "%b\n%b\n%b\n%b\n%b\n" "$line1" "$line2" "$line3" "$line4" "$line5"
