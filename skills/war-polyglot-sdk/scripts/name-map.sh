#!/usr/bin/env bash
# name-map.sh: map one API name to each language's naming convention.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  name-map.sh <name> [--json]

Accepts snake_case, kebab-case, camelCase, PascalCase or space separated words
and prints the name as:
  Python function  snake_case
  TypeScript       camelCase
  C#               PascalCase
  Dart             lowerCamelCase
  Type name        PascalCase

Options:
  --json      print one JSON object
  -h, --help  show this help

Exit codes: 0 success, 64 usage error.
USAGE
}

name="" json=0
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --json) json=1; shift ;;
    -*) echo "name-map.sh: unknown option: $1" >&2; exit 64 ;;
    *) [ -z "$name" ] || { echo "name-map.sh: one name only" >&2; exit 64; }; name=$1; shift ;;
  esac
done
[ -n "$name" ] || { usage >&2; exit 64; }
case "$name" in
  *[!A-Za-z0-9_\ -]*) echo "name-map.sh: use letters, digits, _, - or spaces" >&2; exit 64 ;;
esac

# Split into lowercase words: separators, then camelCase boundaries.
words=$(printf '%s' "$name" \
  | sed -E 's/([a-z0-9])([A-Z])/\1 \2/g; s/([A-Z]+)([A-Z][a-z])/\1 \2/g' \
  | tr '_-' '  ' | tr '[:upper:]' '[:lower:]')

snake=$(printf '%s' "$words" | awk '{ s=$1; for (i=2;i<=NF;i++) s=s "_" $i; print s }')
pascal=$(printf '%s' "$words" | awk '{ for (i=1;i<=NF;i++) printf "%s%s", toupper(substr($i,1,1)), substr($i,2); print "" }')
camel=$(printf '%s' "$pascal" | awk '{ print tolower(substr($0,1,1)) substr($0,2) }')

if [ "$json" -eq 1 ]; then
  printf '{"python":"%s","typescript":"%s","csharp":"%s","dart":"%s","type":"%s"}\n' \
    "$snake" "$camel" "$pascal" "$camel" "$pascal"
else
  printf 'python:     %s\ntypescript: %s\ncsharp:     %s\ndart:       %s\ntype:       %s\n' \
    "$snake" "$camel" "$pascal" "$camel" "$pascal"
fi
