#!/usr/bin/env bash
# check-readme.sh: audit a README against the war-readme standard.
# Output: file:line: rule: message. Exit 0 clean, 1 findings, 64 usage.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: check-readme.sh [README.md]

Checks (default file: ./README.md):
  hero          an H1 or an HTML heading/centered hero
  badge         at least one badge image
  install       an install or quick start heading
  usage         a usage, quick start or example heading
  license       a license heading or link
  links         relative links resolve to existing files
  placeholder   no TODO, FIXME or lorem ipsum
  pair          when README.<lang>.md exists next to it: same number of
                headings and code blocks, and a language switch link in both

Exit codes: 0 clean, 1 findings, 64 usage error.
USAGE
}

file="README.md"
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) file="$1"; shift ;;
  esac
done
[ -f "$file" ] || { echo "No such file: $file" >&2; exit 64; }

count=0
finding() { echo "$file:$1: $2: $3"; count=$((count + 1)); }
dir=$(dirname "$file")

# Prose lines only (fenced code removed, line numbers kept).
prose() { awk '/^[[:space:]]*(```|~~~)/ { f = !f; next } !f { print NR ":" $0 }' "$1"; }

if ! prose "$file" | grep -qE '^[0-9]+:(# |<h1|<div align="center"|<p align="center")'; then
  finding 1 hero "no H1 or centered hero at the top"
fi
if ! grep -qE '!\[[^]]*\]\([^)]*\)|<img ' "$file"; then
  finding 1 badge "no badge or image found"
elif ! grep -qiE 'shields\.io|badge|actions/workflows|img\.shields' "$file"; then
  finding 1 badge "no badge found (expected shields.io or a workflow badge)"
fi
if ! prose "$file" | grep -qiE '^[0-9]+:#{1,4}[[:space:]]+.*(install|quick ?start|getting started|setup)'; then
  finding 1 install "no install or quick start heading"
fi
if ! prose "$file" | grep -qiE '^[0-9]+:#{1,4}[[:space:]]+.*(usage|quick ?start|example|getting started|how to use)'; then
  finding 1 usage "no usage heading"
fi
if ! grep -qiE '^#{1,4}[[:space:]]+.*licen[sc]e|\]\([^)]*LICENSE' "$file"; then
  finding 1 license "no license heading or link"
fi

# Relative links.
while IFS=: read -r n link; do
  target="${link%%#*}"
  target="${target%% *}"
  [ -n "$target" ] || continue
  case "$target" in http:*|https:*|mailto:*|\#*|tel:*) continue ;; esac
  [ -e "$dir/$target" ] || finding "$n" links "broken relative link: $target"
done < <(prose "$file" | awk -F: '{ n=$1; sub(/^[0-9]+:/, "", $0); line=$0
  while (match(line, /\]\([^)]+\)/)) { print n ":" substr(line, RSTART + 2, RLENGTH - 3); line = substr(line, RSTART + RLENGTH) } }')

# Placeholders.
while IFS=: read -r n _; do
  finding "$n" placeholder "TODO, FIXME or lorem ipsum left in the text"
done < <(grep -nIiE 'TODO|FIXME|lorem ipsum' "$file" || true)

# English/translation pair.
base=$(basename "$file")
if [ "$base" = "README.md" ]; then
  for tr in "$dir"/README.*.md; do
    [ -f "$tr" ] || continue
    trname=$(basename "$tr")
    h1=$(prose "$file" | grep -cE '^[0-9]+:#{1,6} ' || true)
    h2=$(prose "$tr" | grep -cE '^[0-9]+:#{1,6} ' || true)
    [ "$h1" -eq "$h2" ] || finding 1 pair "$trname has $h2 headings, README.md has $h1"
    c1=$(grep -cE '^[[:space:]]*(```|~~~)' "$file" || true)
    c2=$(grep -cE '^[[:space:]]*(```|~~~)' "$tr" || true)
    [ "$c1" -eq "$c2" ] || finding 1 pair "$trname has $((c2 / 2)) code blocks, README.md has $((c1 / 2))"
    grep -q "$trname" "$file" || finding 1 pair "README.md has no language switch link to $trname"
    grep -q "README.md" "$tr" || finding 1 pair "$trname has no language switch link to README.md"
  done
fi

if [ "$count" -gt 0 ]; then
  echo "$count finding(s)" >&2
  exit 1
fi
echo "clean"
