#!/usr/bin/env bash
# Shrink long test output to failing test names, error lines and file:line locations.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: summarize-log.sh [file|-] [--max N]

Reads test output from a file or standard input (- or no argument) and prints at
most N lines (default 15) with duplicates removed:
  FAIL <test name>            failing tests (Vitest, Jest, pytest, dotnet test, flutter test)
  ERROR <message>             error, exception and assertion lines (Expected/Received/Actual)
  file:line: failure-location a source location from a stack trace or failure line
Lines are capped to 160 characters. Space is shared between the three kinds, so a
long list of failures cannot hide the first error.

Exit codes: 0 no failure found (prints "no failures found"), 1 failures found,
64 usage error.
USAGE
}

max=15
input="-"
seen_input=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --max) [[ $# -ge 2 && "$2" =~ ^[0-9]+$ && "$2" -ge 1 ]] || { usage >&2; exit 64; }; max="$2"; shift 2 ;;
    -) input="-"; seen_input=1; shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) [[ $seen_input -eq 0 ]] || { usage >&2; exit 64; }; input="$1"; seen_input=1; shift ;;
  esac
done
if [[ "$input" != "-" && ! -f "$input" ]]; then echo "Not found: $input" >&2; exit 64; fi

esc="$(printf '\033')"
result="$(
  if [[ "$input" == "-" ]]; then cat; else cat "$input"; fi |
  sed -e "s/${esc}\[[0-9;]*[A-Za-z]//g" -e 's/\r$//' |
  awk -v MAX="$max" '
    function clip(s) { sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]+$/, "", s); if (length(s) > 160) s = substr(s, 1, 157) "..."; return s }
    function add(kind, text) {
      text = clip(text)
      if (text == "" || (kind SUBSEP text) in seen) return
      seen[kind SUBSEP text] = 1
      cnt[kind]++; item[kind, cnt[kind]] = text
    }
    {
      line = $0
      if (line ~ /^[[:space:]]*(FAIL|FAILED)[[:space:]]/) { t = line; sub(/^[[:space:]]*(FAIL|FAILED)[[:space:]]+/, "", t); add("F", t) }
      else if (line ~ /^[[:space:]]*(×|✕|✗)[[:space:]]/) { t = line; sub(/^[[:space:]]*(×|✕|✗)[[:space:]]+/, "", t); sub(/[[:space:]]+[0-9]+ ?m?s$/, "", t); add("F", t) }
      else if (line ~ /^[[:space:]]*●[[:space:]]/ && line !~ /Console/) { t = line; sub(/^[[:space:]]*●[[:space:]]+/, "", t); add("F", t) }
      else if (line ~ /^_{3,} .+ _{3,}$/) { t = line; gsub(/^_+ | _+$/, "", t); add("F", t) }
      else if (line ~ /^[[:space:]]*Failed[[:space:]]+[A-Za-z_][A-Za-z0-9_.<>(), ]*\[/) { t = line; sub(/^[[:space:]]*Failed[[:space:]]+/, "", t); add("F", t) }
      else if (line ~ /^[[:space:]]*X[[:space:]]+[A-Za-z_][A-Za-z0-9_.<>(), ]*\[/) { t = line; sub(/^[[:space:]]*X[[:space:]]+/, "", t); add("F", t) }
      else if (line ~ /\[E\][[:space:]]*$/) { t = line; sub(/\[E\][[:space:]]*$/, "", t); sub(/^[0-9:]+ \+[0-9]+( ~[0-9]+)? -[0-9]+: /, "", t); add("F", t) }
      else if (line ~ /(AssertionError|Error Message:|[A-Za-z]Error:|[A-Za-z]Exception:|^[[:space:]]*E[[:space:]]+[^[:space:]]|^[[:space:]]*(Expected|Received|Actual|Which):?|Assert\.[A-Za-z]+\(|expected .* (to|but|got)|Expected: |Actual: )/ \
               && line !~ /^[[:space:]]*at /) add("E", line)
      if (match(line, /[A-Za-z0-9_.\/\\-]+\.(ts|tsx|js|jsx|mjs|cjs|py|cs|dart):[0-9]+/) && line !~ /node_modules|site-packages|\/usr\/lib/) {
        loc = substr(line, RSTART, RLENGTH); add("A", loc)
      } else if (match(line, /[A-Za-z0-9_.\/\\-]+\.cs:line [0-9]+/) && line !~ /node_modules/) {
        loc = substr(line, RSTART, RLENGTH); sub(/:line /, ":", loc); add("A", loc)
      }
    }
    END {
      total = cnt["F"] + cnt["E"] + cnt["A"]
      if (cnt["F"] == 0 && cnt["E"] == 0) { exit 3 }
      split("F E A", kinds, " ")
      q["F"] = int(MAX * 0.4 + 0.5); q["E"] = int(MAX * 0.4 + 0.5); q["A"] = MAX - q["F"] - q["E"]
      used = 0
      for (k = 1; k <= 3; k++) { kd = kinds[k]; take[kd] = (cnt[kd] < q[kd]) ? cnt[kd] : q[kd]; used += take[kd] }
      for (k = 1; k <= 3 && used < MAX; k++) {
        kd = kinds[k]
        while (take[kd] < cnt[kd] && used < MAX) { take[kd]++; used++ }
      }
      for (k = 1; k <= 3; k++) {
        kd = kinds[k]
        for (j = 1; j <= take[kd]; j++) {
          if (kd == "F") print "FAIL " item[kd, j]
          else if (kd == "E") print "ERROR " item[kd, j]
          else print item[kd, j] ": failure-location"
        }
      }
    }'
)" && rc=0 || rc=$?
if [[ $rc -eq 3 ]]; then echo "no failures found"; exit 0; fi
[[ $rc -eq 0 ]] || exit "$rc"
printf '%s\n' "$result"
exit 1
