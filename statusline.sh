#!/usr/bin/env bash
# claude-statusline — Rainbow two-line status bar for Claude Code
# https://github.com/chenqin231/claude-statusline
#
# Line 1: Model | Ctx | Cost | Git | CWD
# Line 2: Session | Style | Vim | Agent | Worktree | Rate | Ver
#
# Dependencies: jq, git (optional)

input=$(cat)
jq_get() { echo "$input" | jq -r "$1 // empty"; }

# ── ANSI 256-color rainbow palette ───────────────────────────────────────────
R='\033[0m'
DIM='\033[2m'
BOLD='\033[1m'
RED='\033[38;5;196m'
ORANGE='\033[38;5;208m'
GOLD='\033[38;5;220m'
YELLOW='\033[38;5;226m'
LIME='\033[38;5;118m'
GREEN='\033[38;5;46m'
CYAN='\033[38;5;51m'
SKY='\033[38;5;75m'
BLUE='\033[38;5;33m'
PURPLE='\033[38;5;141m'
MAGENTA='\033[38;5;201m'
PINK='\033[38;5;213m'

# ── Extract fields ───────────────────────────────────────────────────────────

# Model
model=$(jq_get '.model.display_name')
[ -z "$model" ] && model=$(jq_get '.model.id')

# Context window usage
used_pct=$(jq_get '.context_window.used_percentage')
[ -n "$used_pct" ] && ctx=$(printf "%.0f%%" "$used_pct")

# Cost approximation (cumulative tokens × model pricing)
total_in=$(jq_get '.context_window.total_input_tokens')
total_out=$(jq_get '.context_window.total_output_tokens')
if [ -n "$total_in" ] && [ "$total_in" != "0" ]; then
  cost=$(awk "BEGIN { printf \"\$%.4f\", ($total_in/1000000)*3 + ($total_out/1000000)*15 }")
fi

# Git branch with status icon
#   ● main/master  = trunk
#   ◎ feature-name = feature branch
#   ○ a3b2c1d      = detached HEAD
cwd=$(jq_get '.workspace.current_dir')
[ -z "$cwd" ] && cwd=$(jq_get '.cwd')
if [ -n "$cwd" ] && git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git -C "$cwd" -c core.useBuiltinFSMonitor=false symbolic-ref --short HEAD 2>/dev/null \
           || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    case "$branch" in
      main|master) git_icon="●" ;;
      *)
        if echo "$branch" | grep -qE '^[0-9a-f]{6,}$'; then
          git_icon="○"
        else
          git_icon="◎"
        fi
        ;;
    esac
    git_display="$git_icon $branch"
  fi
else
  git_display="None"
fi

# CWD (shorten $HOME to ~)
display_cwd="${cwd/#$HOME/\~}"

# Session
session_name=$(jq_get '.session_name')
session_id=$(jq_get '.session_id')
[ -n "$session_name" ] && sess="$session_name" || sess="${session_id:0:8}"

# Output style (hidden when "default")
output_style=$(jq_get '.output_style.name')
[ "$output_style" = "default" ] && output_style=""

# Vim mode
vim_mode=$(jq_get '.vim.mode')

# Agent name
agent_name=$(jq_get '.agent.name')

# Worktree
worktree_name=$(jq_get '.worktree.name')
worktree_branch=$(jq_get '.worktree.branch')
if [ -n "$worktree_name" ]; then
  wt="$worktree_name"
  [ -n "$worktree_branch" ] && wt="$wt($worktree_branch)"
fi

# Rate limits
five_pct=$(jq_get '.rate_limits.five_hour.used_percentage')
week_pct=$(jq_get '.rate_limits.seven_day.used_percentage')
rate=""
[ -n "$five_pct" ] && rate="5h:$(printf '%.0f' "$five_pct")%"
[ -n "$week_pct" ] && { [ -n "$rate" ] && rate="$rate 7d:$(printf '%.0f' "$week_pct")%" || rate="7d:$(printf '%.0f' "$week_pct")%"; }

# Version
version=$(jq_get '.version')

# ── Assemble output ──────────────────────────────────────────────────────────

line1=""
line2=""
sep=""
sep2=""

add_field() {
  local lc="$1" vc="$2" label="$3" value="$4" target="$5"
  [ -z "$value" ] && return
  if [ "$target" = "1" ]; then
    line1+="${sep}${lc}${label}: ${vc}${value}${R}"
    sep="${DIM} | ${R}"
  else
    line2+="${sep2}${lc}${label}: ${vc}${value}${R}"
    sep2="${DIM} | ${R}"
  fi
}

# Line 1 — rainbow left to right: red → gold → green → cyan → blue
add_field "$RED"    "$ORANGE"  "Model" "$model"        1
add_field "$GOLD"   "$YELLOW"  "Ctx"   "$ctx"          1
add_field "$GREEN"  "$LIME"    "Cost"  "$cost"         1
add_field "$CYAN"   "$SKY"     "Git"   "$git_display"  1
add_field "$BLUE"   "$PURPLE"  "CWD"   "$display_cwd"  1

# Line 2 — rainbow continued: magenta → orange → lime → sky → purple → yellow → pink
add_field "$MAGENTA" "$PINK"    "Session"  "$sess"          2
add_field "$ORANGE"  "$GOLD"    "Style"    "$output_style"  2
add_field "$LIME"    "$GREEN"   "Vim"      "$vim_mode"      2
add_field "$SKY"     "$CYAN"    "Agent"    "$agent_name"    2
add_field "$PURPLE"  "$BLUE"    "Worktree" "$wt"            2
add_field "$YELLOW"  "$ORANGE"  "Rate"     "$rate"          2
add_field "$PINK"    "$MAGENTA" "Ver"      "$version"       2

printf "%b\n%b\n" "$line1" "$line2"
