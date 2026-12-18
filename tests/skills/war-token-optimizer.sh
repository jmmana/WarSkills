#!/usr/bin/env bash
# Smoke test for war-token-optimizer. Run from the repo root.
set -euo pipefail
c=$PWD/skills/war-token-optimizer/scripts/classify-task.sh
fail() { echo "FAIL war-token-optimizer: $1" >&2; exit 1; }
bash "$c" --help >/dev/null || fail "help"
check() {
  local out
  out=$(bash "$c" "$1" | awk '{print $1; exit}')
  [ "$out" = "$2" ] || fail "'$1' -> $out (expected $2)"
}
check "Fix the typo in README" haiku
check "Find where the session token is created" haiku
check "Add pagination to the users endpoint with tests" sonnet
check "Refactor the auth module and fix the failing test" sonnet
check "Design the plugin architecture and compare the trade-offs" opus
echo "ok war-token-optimizer"
