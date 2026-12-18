#!/usr/bin/env bash
# List source files over a line limit, with their top-level definition count.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: find-large-files.sh [--max-lines N] [--top N] [paths...]

Lists TypeScript/JavaScript, Python, C# and Dart files longer than N lines
(default 300), largest first, with the number of top-level definitions
(functions, classes, types, constants) as a hint of how many responsibilities
the file mixes. Default paths: current directory. Default --top: 20.

Skipped: node_modules, dist, build, .git, vendor, bin, obj, and generated files
(*.min.js, *.d.ts, *.g.cs, *.g.dart, *.freezed.dart).

Output: file:1: file-too-long: N lines (max L), D top-level definitions
Exit codes: 0 nothing over the limit, 1 at least one file over, 64 usage error.
USAGE
}

max_lines=300
top=20
paths=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --max-lines) [[ $# -ge 2 && "$2" =~ ^[0-9]+$ ]] || { usage >&2; exit 64; }; max_lines="$2"; shift 2 ;;
    --top) [[ $# -ge 2 && "$2" =~ ^[0-9]+$ ]] || { usage >&2; exit 64; }; top="$2"; shift 2 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) paths+=("$1"); shift ;;
  esac
done
[[ ${#paths[@]} -gt 0 ]] || paths=(.)
for p in "${paths[@]}"; do [[ -e "$p" ]] || { echo "Not found: $p" >&2; exit 64; }; done

count_definitions() {
  case "$1" in
    *.py) grep -cE '^(async[[:space:]]+)?(def|class)[[:space:]]+[A-Za-z_]|^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(:[^=]+)?=[^=]' "$1" || true ;;
    *.cs) grep -cE '(^|[[:space:]])(class|struct|interface|enum|record)[[:space:]]+[A-Za-z_]' "$1" || true ;;
    *.dart) grep -cE '^(abstract[[:space:]]+)?(class|mixin|enum|extension|typedef)[[:space:]]+[A-Za-z_]|^(const|final|var)[[:space:]]|^[A-Za-z_][A-Za-z0-9_<>?, ]*[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*\(' "$1" || true ;;
    *) grep -cE '^(export[[:space:]]+)?(default[[:space:]]+)?(async[[:space:]]+)?(function|class|interface|type|enum|const|let|var|abstract[[:space:]]+class)[[:space:]*]+[A-Za-z_$]' "$1" || true ;;
  esac
}

found="$(find "${paths[@]}" -type f \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' -o -name '*.mjs' -o -name '*.cjs' \
    -o -name '*.py' -o -name '*.cs' -o -name '*.dart' \) \
  -not -path '*/node_modules/*' -not -path '*/dist/*' -not -path '*/build/*' -not -path '*/.git/*' \
  -not -path '*/vendor/*' -not -path '*/bin/*' -not -path '*/obj/*' \
  -not -name '*.min.js' -not -name '*.d.ts' -not -name '*.g.cs' -not -name '*.g.dart' -not -name '*.freezed.dart' |
  while IFS= read -r file; do
    lines="$(wc -l < "$file" | tr -d ' ')"
    [[ $lines -gt $max_lines ]] || continue
    printf '%s\t%s\t%s\n' "$lines" "$file" "$(count_definitions "$file")"
  done | sort -t$'\t' -k1,1nr -k2,2 | head -n "$top")"

[[ -n "$found" ]] || { echo "find-large-files: no file over $max_lines lines" >&2; exit 0; }
printf '%s\n' "$found" | awk -F'\t' -v max="$max_lines" '{ printf "%s:1: file-too-long: %d lines (max %d), %d top-level definitions\n", $2, $1, max, $3 }'
exit 1
