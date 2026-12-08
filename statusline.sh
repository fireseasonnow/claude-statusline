#!/usr/bin/env bash
# Newline-delimited, not tab: bash collapses consecutive tabs, so an absent
# .effort would shift every column.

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
    # used_percentage disagrees with tokens/size (82608/1000000 reported as 21)
    (.context_window as $c
      | if ($c.context_window_size // 0) > 0
        then ($c.total_input_tokens // 0) * 100 / $c.context_window_size
        else ($c.used_percentage // 0) end
      | round),
    (.context_window.total_input_tokens // 0),
    (.context_window.context_window_size // 0)
  ] | .[]' 2>/dev/null
)

[ -n "$model" ] || model="?"
case $pct  in ''|*[!0-9]*) pct=0  ;; esac
case $used in ''|*[!0-9]*) used=0 ;; esac
case $size in ''|*[!0-9]*) size=0 ;; esac

dim=$'\033[38;5;244m'
blue=$'\033[38;5;68m'
plum=$'\033[38;5;98m'
reset=$'\033[0m'

if   [ "$pct" -ge 80 ]; then ctxc=$'\033[38;5;167m'
elif [ "$pct" -ge 50 ]; then ctxc=$'\033[38;5;172m'
else                         ctxc=$'\033[38;5;71m'
fi

fmt_k() {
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
