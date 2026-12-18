#!/usr/bin/env bash
# Smoke test for war-size-budget (no network: --file mode only).
set -euo pipefail
S=skills/war-size-budget/scripts/measure-size.sh
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail() { echo "FAIL war-size-budget: $1" >&2; exit 1; }
head -c 20000 /dev/zero | tr '\0' 'a' > "$d/a.js"
bash "$S" --help >/dev/null || fail help
out=$(bash "$S" --file "$d/a.js") || fail "plain run"
echo "$out" | grep -q "gzip -9: " || fail "size line"
size=$(gzip -9 -c "$d/a.js" | wc -c | tr -d ' ')
bash "$S" --file "$d/a.js" --budget $((size + 10)) >/dev/null || fail "within budget"
rc=0; out=$(bash "$S" --file "$d/a.js" --budget $((size - 1))) || rc=$?
[ "$rc" -eq 1 ] || fail "over budget exit"
echo "$out" | grep -q "over-budget" || fail "over message"
bash "$S" --file "$d/a.js" --reference "$size" --margin 5 >/dev/null || fail "reference ok"
rc=0; bash "$S" --file "$d/a.js" --reference $((size * 2 / 3)) --margin 5 >/dev/null || rc=$?
[ "$rc" -eq 1 ] || fail "reference over"
bash "$S" --file "$d/a.js" --json | grep -q '"gzip_bytes":' || fail json
rc=0; bash "$S" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 64 ] || fail "usage exit"
rc=0; bash "$S" --file "$d/none.js" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 64 ] || fail "missing file"
echo "PASS war-size-budget"
