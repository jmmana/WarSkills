#!/usr/bin/env bash
# Smoke test for war-file-splitter: scripts/find-large-files.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
script="$PWD/skills/war-file-splitter/scripts/find-large-files.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL war-file-splitter: $*" >&2; exit 1; }

bash "$script" --help | grep -q 'Usage' || fail "--help"
rc=0; bash "$script" --bogus >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "bad option should exit 64, got $rc"
rc=0; bash "$script" --max-lines abc >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "bad number should exit 64, got $rc"
rc=0; bash "$script" "$tmp/missing" >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "missing path should exit 64, got $rc"

mkdir -p "$tmp/src" "$tmp/node_modules/pkg" "$tmp/dist"
{ for i in $(seq 1 12); do echo "export function fn$i() { return $i; }"; done; for i in $(seq 1 40); do echo "// filler $i"; done; } > "$tmp/src/utils.ts"
{ echo "class Big:"; for i in $(seq 1 60); do echo "    x$i = $i"; done; echo "def helper():"; echo "    return 1"; } > "$tmp/src/big.py"
{ for i in $(seq 1 30); do echo "// small $i"; done; } > "$tmp/src/small.ts"
seq 1 200 > "$tmp/node_modules/pkg/huge.js"
seq 1 200 > "$tmp/dist/bundle.js"
seq 1 200 > "$tmp/src/app.min.js"
seq 1 200 > "$tmp/src/types.d.ts"

out="$tmp/out"
rc=0; bash "$script" --max-lines 50 "$tmp" >"$out" 2>/dev/null || rc=$?
[[ $rc -eq 1 ]] || fail "files over limit should exit 1, got $rc"
head -n1 "$out" | grep -q 'big.py:1: file-too-long: 63 lines (max 50)' || { cat "$out"; fail "largest first / line count"; }
grep -q 'utils.ts:1: file-too-long: 52 lines (max 50), 12 top-level definitions' "$out" || { cat "$out"; fail "ts definitions count"; }
grep -q 'small.ts' "$out" && fail "small file listed"
grep -Eq 'node_modules|dist/|min\.js|\.d\.ts' "$out" && fail "skipped paths listed"
[[ "$(bash "$script" --max-lines 50 --top 1 "$tmp" 2>/dev/null | wc -l | tr -d ' ')" -eq 1 ]] || fail "--top"
rc=0; bash "$script" --max-lines 500 "$tmp" >/dev/null 2>&1 || rc=$?
[[ $rc -eq 0 ]] || fail "nothing over limit should exit 0, got $rc"

echo "PASS war-file-splitter"
