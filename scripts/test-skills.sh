#!/usr/bin/env bash
# test-skills.sh: run every tests/skills/*.sh smoke test and print a summary.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: test-skills.sh [--help]

Runs every tests/skills/*.sh from the repository root. Prints one line per
test and a summary. Exits 1 if any test fails.
USAGE
}

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  "") ;;
  *) usage >&2; exit 64 ;;
esac

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

pass=0
fail=0
for t in tests/skills/*.sh; do
  [ -f "$t" ] || continue
  if bash "$t" >/dev/null 2>&1; then
    echo "PASS $t"
    pass=$((pass + 1))
  else
    echo "FAIL $t"
    fail=$((fail + 1))
  fi
done

echo "Summary: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
