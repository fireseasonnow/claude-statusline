#!/usr/bin/env bash
cd "$(dirname "$0")" || exit 1

fail=0

check() {
  local name=$1 input=$2 want=$3 got
  got=$(printf '%s' "$input" | ./statusline.sh | sed $'s/\033\\[[0-9;]*m//g')
  if [ "$got" = "$want" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name"
    echo "     want: $want"
    echo "     got:  $got"
    fail=1
  fi
}

check_color() {
  local name=$1 input=$2 code=$3 pct=$4
  if printf '%s' "$input" | ./statusline.sh | grep -q $'\033\\['"$code"'m'"$pct"'%'; then
    echo "ok   $name"
  else
    echo "FAIL $name: expected $pct% in color $code"
    fail=1
  fi
}

check "percentage from tokens, not used_percentage" \
  '{"model":{"display_name":"Opus 5.5"},"effort":{"level":"high"},"context_window":{"used_percentage":21,"total_input_tokens":82608,"context_window_size":1000000}}' \
  'Opus 5.5 · high · 8% 82k/1000k'

check "no effort level" \
  '{"model":{"display_name":"Sonnet"},"context_window":{"used_percentage":64,"total_input_tokens":128000,"context_window_size":200000}}' \
  'Sonnet · 64% 128k/200k'

check "falls back to used_percentage without a window size" \
  '{"model":{"display_name":"X"},"context_window":{"used_percentage":88}}' \
  'X · 88%'

check "small token count" \
  '{"model":{"display_name":"X"},"context_window":{"total_input_tokens":1234,"context_window_size":200000}}' \
  'X · 1% 1.2k/200k'

check "under 1000 tokens" \
  '{"model":{"display_name":"X"},"context_window":{"total_input_tokens":512,"context_window_size":200000}}' \
  'X · 0% 512/200k'

check "malformed input" 'garbage' '? · 0%'

check "empty input" '' '? · 0%'

check_color "green below 50%, despite a high used_percentage" \
  '{"model":{"display_name":"X"},"context_window":{"used_percentage":85,"total_input_tokens":300000,"context_window_size":1000000}}' \
  '38;5;71' 30

check_color "orange from 50%" \
  '{"model":{"display_name":"X"},"context_window":{"total_input_tokens":100000,"context_window_size":200000}}' \
  '38;5;172' 50

check_color "red from 80%" \
  '{"model":{"display_name":"X"},"context_window":{"total_input_tokens":180000,"context_window_size":200000}}' \
  '38;5;167' 90

exit $fail
