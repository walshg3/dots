#!/bin/bash
# Claude Code status line - Catppuccin Mocha powerline
# Look: chained powerline segments (tjhanley gist style)
# Data: model/effort/fast, dir, git, context, lines +/-, 7-day limit, cost
# Needs: jq, git, a Nerd Font

input=$(cat)

IFS=$'\x1f' read -r MODEL CWD PCT COST ADDED REMOVED EFFORT FAST RL_PCT RL_RESET < <(
  echo "$input" | jq -r '[
    (.model.display_name // "Claude"),
    (.workspace.current_dir // .cwd // ""),
    (.context_window.used_percentage // ""),
    (.cost.total_cost_usd // ""),
    (.cost.total_lines_added // 0),
    (.cost.total_lines_removed // 0),
    (.effort.level // ""),
    (.fast_mode // false),
    (.rate_limits.seven_day.used_percentage // ""),
    (.rate_limits.seven_day.resets_at // "")
  ] | map(tostring) | join("\u001f")'
)
# Current folder name only (~ for home, / for root)
case "$CWD" in
  "$HOME") DIR="~" ;;
  /)       DIR="/" ;;
  *)       DIR="${CWD%/}"; DIR="${DIR##*/}" ;;
esac

# Catppuccin Mocha (r;g;b)
BLUE="137;180;250"; PINK="245;194;231"; GREEN="166;227;161"; YELLOW="249;226;175"
RED="243;139;168"; MAUVE="203;166;247"; TEAL="148;226;213"; LAVENDER="180;190;254"
PEACH="250;179;135"; BASE="30;30;46"; OVERLAY0="108;112;134"

BOLD='\033[1m'; RESET='\033[0m'

# Glyphs as UTF-8 bytes so the source stays ASCII
SEP=$'\xee\x82\xb0'      # U+E0B0 powerline arrow
CAP_L=$'\xee\x82\xb6'    # U+E0B6 left round cap
CAP_R=$'\xee\x82\xb4'    # U+E0B4 right round cap
CHIP=$'\xef\x8b\x9b'     # U+F2DB microchip
FOLDER=$'\xef\x81\xbb'   # U+F07B folder
BRANCH=$'\xee\x82\xa0'   # U+E0A0 branch
TIMER=$'\xf3\xb0\x94\x9f' # U+F051F timer sand
BOLT=$'\xe2\x9a\xa1'     # U+26A1
DOT=$'\xe2\x97\x8f'      # U+25CF
MIDDOT=$'\xc2\xb7'       # U+00B7
MINUS=$'\xe2\x88\x92'    # U+2212
HEAVY=$'\xe2\x94\x81'    # U+2501 bar filled
LIGHT=$'\xe2\x94\x80'    # U+2500 bar empty

# Chained segments: first gets a left cap, each next one an arrow, last a right cap
LINE=""; LAST=""
seg() { # seg <bg> <text>
  if [ -z "$LAST" ]; then
    LINE="${RESET}\033[38;2;${1}m${CAP_L}"
  else
    LINE="${LINE}\033[38;2;${LAST}m\033[48;2;${1}m${SEP}"
  fi
  LINE="${LINE}\033[48;2;${1}m\033[38;2;${BASE}m${BOLD} ${2} "
  LAST="$1"
}

# Model + effort + fast
[ "$EFFORT" = "medium" ] && EFFORT="med"
TAGS=""
[ -n "$EFFORT" ] && TAGS+=" ${MIDDOT} ${EFFORT}"
[ "$FAST" = "true" ] && TAGS+=" ${BOLT}"
seg "$BLUE" "${CHIP} ${MODEL}${TAGS}"

# Directory
[ -n "$DIR" ] && seg "$PINK" "${FOLDER} ${DIR}"

# Git (cached 5s to avoid lag on big repos)
KEY=$(printf '%s' "$CWD" | md5 2>/dev/null || printf '%s' "$CWD" | md5sum | cut -d' ' -f1)
CACHE="/tmp/statusline-git-cache-${KEY}"
age=$(( $(date +%s) - $(stat -f %m "$CACHE" 2>/dev/null || echo 0) ))
if [ ! -f "$CACHE" ] || [ "$age" -gt 5 ]; then
  if [ -n "$CWD" ] && git -C "$CWD" rev-parse --git-dir >/dev/null 2>&1; then
    b=$(git -C "$CWD" --no-optional-locks branch --show-current 2>/dev/null)
    [ -z "$b" ] && b=$(git -C "$CWD" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
    d=0; [ -n "$(git -C "$CWD" --no-optional-locks status --porcelain 2>/dev/null | head -1)" ] && d=1
    printf '1|%s|%s\n' "$b" "$d" > "$CACHE"
  else
    printf '0||0\n' > "$CACHE"
  fi
fi
IFS='|' read -r IS_GIT GIT_BRANCH GIT_DIRTY < "$CACHE"
if [ "$IS_GIT" = "1" ]; then
  if [ "$GIT_DIRTY" = "1" ]; then seg "$YELLOW" "${BRANCH} ${GIT_BRANCH} ${DOT}"
  else seg "$GREEN" "${BRANCH} ${GIT_BRANCH}"; fi
fi

# Context: 10-cell bar, color shifts as it fills
if [ -n "$PCT" ]; then
  p=${PCT%.*}
  if   [ "$p" -ge 85 ]; then c=$RED
  elif [ "$p" -ge 60 ]; then c=$YELLOW
  else c=$MAUVE; fi
  f=$(( p / 10 )); [ "$f" -gt 10 ] && f=10
  bar="\033[38;2;${BASE}m"
  for ((i = 0; i < f; i++)); do bar+="$HEAVY"; done
  bar+="\033[38;2;${OVERLAY0}m"
  for ((i = f; i < 10; i++)); do bar+="$LIGHT"; done
  bar+="\033[38;2;${BASE}m"
  seg "$c" "${bar} ${p}%"
fi

# Lines changed
if [ "$ADDED" != "0" ] || [ "$REMOVED" != "0" ]; then
  seg "$TEAL" "+${ADDED} ${MINUS}${REMOVED}"
fi

# 7-day rate limit + reset time
if [ -n "$RL_PCT" ]; then
  r=${RL_PCT%.*}
  if   [ "$r" -ge 85 ]; then c=$RED
  elif [ "$r" -ge 60 ]; then c=$YELLOW
  else c=$LAVENDER; fi
  rs=""
  if [ -n "$RL_RESET" ]; then
    if [ $(( RL_RESET - $(date +%s) )) -lt 86400 ]; then
      rs=" ${MIDDOT} $(date -r "$RL_RESET" +%-I%p | tr 'APM' 'apm')"
    else
      rs=" ${MIDDOT} $(date -r "$RL_RESET" +%a)"
    fi
  fi
  seg "$c" "${TIMER} ${r}%${rs}"
fi

# Cost
[ -n "$COST" ] && seg "$PEACH" "\$$(printf '%.2f' "$COST")"

LINE="${LINE}${RESET}\033[38;2;${LAST}m${CAP_R}${RESET}"
printf '%b\n' "$LINE"
