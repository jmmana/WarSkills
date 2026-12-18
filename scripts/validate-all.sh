#!/usr/bin/env bash
# Validate every skills/*/ directory and enforce the war- prefix.
set -euo pipefail

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  echo "Usage: $0"; echo "Validates every skills/*/ and requires the war- prefix. Exits non-zero on any failure."; exit 0
fi
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
total=0; failed=0
for dir in "$root"/skills/*/; do
  [[ -d "$dir" ]] || continue
  dir="${dir%/}"; total=$((total + 1))
  base="$(basename "$dir")"
  if [[ "$base" != war-* ]]; then
    echo "ERROR: $base must start with war-" >&2; failed=$((failed + 1)); continue
  fi
  "$root/scripts/validate-skill.sh" "$dir" || failed=$((failed + 1))
done
echo "Summary: $total skill(s), $((total - failed)) valid, $failed failed"
[[ $failed -eq 0 ]]
