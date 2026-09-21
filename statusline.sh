#!/usr/bin/env bash
# Claude Code status line: model · effort · context usage
# Reads the session JSON on stdin (schema: statusLine in settings.json).
# Fields used: .model.display_name, .effort.level, .context_window.*
#
# Note: fields are read newline-delimited, not tab-delimited. Tab is an IFS
# whitespace char, so bash collapses consecutive tabs and an absent .effort
# (models without effort support omit the key) would shift every column.

{
  IFS= read -r model
  IFS= read -r effort
  IFS= read -r pct
  IFS= read -r used
  IFS= read -r size
} < <(
  jq -r '[
    (.model.display_name // "?"),
    (.effort.level // ""),
    (.context_window.used_percentage // 0 | round),
    (.context_window.total_input_tokens // 0),
    (.context_window.context_window_size // 0)
  ] | .[]' 2>/dev/null
)

# guard against jq failing outright on malformed stdin
[ -n "$model" ] || model="?"
case $pct  in ''|*[!0-9]*) pct=0  ;; esac
case $used in ''|*[!0-9]*) used=0 ;; esac
case $size in ''|*[!0-9]*) size=0 ;; esac

# mid-tone 256 colors: theme is "auto", so these need contrast on light AND dark
dim=$'\033[38;5;244m'
blue=$'\033[38;5;68m'
plum=$'\033[38;5;98m'
reset=$'\033[0m'

# context color ramps with pressure
if   [ "$pct" -ge 80 ]; then ctxc=$'\033[38;5;167m'
elif [ "$pct" -ge 50 ]; then ctxc=$'\033[38;5;172m'
else                         ctxc=$'\033[38;5;71m'
fi

fmt_k() { # 46231 -> 46k, 1200 -> 1.2k
  if   [ "$1" -ge 10000 ]; then echo "$(( $1 / 1000 ))k"
  elif [ "$1" -ge 1000  ]; then echo "$(( $1 / 100 ))" | sed 's/\(.\)$/.\1k/'
  else echo "$1"
  fi
}

out="${blue}${model}${reset}"
[ -n "$effort" ] && out="${out} ${dim}·${reset} ${plum}${effort}${reset}"
out="${out} ${dim}·${reset} ${ctxc}${pct}%${reset}"
[ "$size" -gt 0 ] && out="${out} ${dim}$(fmt_k "$used")/$(fmt_k "$size")${reset}"

printf '%s' "$out"
