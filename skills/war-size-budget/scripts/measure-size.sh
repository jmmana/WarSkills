#!/usr/bin/env bash
# measure-size.sh: measure first-load size (gzip -9 bytes) and check a budget.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  measure-size.sh --entry FILE [options]   bundle with esbuild (needs Node), then gzip -9
  measure-size.sh --file FILE  [options]   gzip -9 an already-built file

Options:
  --budget BYTES      fail when gzip size is above BYTES
  --reference BYTES   reference size; budget = reference * (1 + margin/100)
  --margin PERCENT    margin over the reference (default 5)
  --json              print one JSON object
  -h, --help          show this help

--entry runs: npx --yes esbuild FILE --bundle --minify --format=esm
CSS is not measured unless it is part of the bundled or given file.

Exit codes: 0 within budget (or no budget), 1 over budget, 64 usage error.
USAGE
}

die() { echo "measure-size.sh: $1" >&2; exit 64; }
is_num() { case "$1" in ''|*[!0-9.]*) return 1 ;; *) return 0 ;; esac; }

mode="" target="" budget="" reference="" margin=5 json=0
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --entry) [ $# -ge 2 ] || die "--entry needs a file"; mode=entry; target=$2; shift 2 ;;
    --file) [ $# -ge 2 ] || die "--file needs a file"; mode="file"; target=$2; shift 2 ;;
    --budget) [ $# -ge 2 ] || die "--budget needs a value"; budget=$2; shift 2 ;;
    --reference) [ $# -ge 2 ] || die "--reference needs a value"; reference=$2; shift 2 ;;
    --margin) [ $# -ge 2 ] || die "--margin needs a value"; margin=$2; shift 2 ;;
    --json) json=1; shift ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -n "$mode" ] || die "give --entry FILE or --file FILE (see --help)"
[ -f "$target" ] || die "file not found: $target"
for v in "$budget" "$reference" "$margin"; do
  if [ -n "$v" ] && ! is_num "$v"; then die "not a number: $v"; fi
done

if [ "$mode" = entry ]; then
  command -v npx >/dev/null 2>&1 || die "npx not found (Node is required for --entry)"
  size=$(npx --yes esbuild "$target" --bundle --minify --format=esm | gzip -9 -c | wc -c | tr -d ' ')
else
  size=$(gzip -9 -c "$target" | wc -c | tr -d ' ')
fi

if [ -z "$budget" ] && [ -n "$reference" ]; then
  budget=$(awk -v r="$reference" -v m="$margin" 'BEGIN { printf "%d", r * (1 + m / 100) }')
fi

status=ok
if [ -n "$budget" ] && [ "$size" -gt "${budget%.*}" ]; then status=over; fi

if [ "$json" -eq 1 ]; then
  printf '{"file":"%s","mode":"%s","gzip_bytes":%s,"budget_bytes":%s,"status":"%s"}\n' \
    "$target" "$mode" "$size" "${budget:-null}" "$status"
else
  echo "$target: gzip -9: $size bytes"
  if [ -n "$budget" ]; then
    if [ "$status" = over ]; then
      echo "$target:1: over-budget: $size bytes > budget ${budget%.*} bytes"
    else
      echo "$target: within budget (${budget%.*} bytes)"
    fi
  fi
fi
[ "$status" = ok ] || exit 1
exit 0
