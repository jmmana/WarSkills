#!/usr/bin/env bash
# Smoke test for war-polyglot-sdk.
set -euo pipefail
N=skills/war-polyglot-sdk/scripts/name-map.sh
V=skills/war-polyglot-sdk/scripts/check-vectors.sh
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail() { echo "FAIL war-polyglot-sdk: $1" >&2; exit 1; }
bash "$N" --help >/dev/null || fail help
bash "$V" --help >/dev/null || fail help
out=$(bash "$N" validate_tax_id)
echo "$out" | grep -q "python:     validate_tax_id" || fail py
echo "$out" | grep -q "typescript: validateTaxId" || fail ts
echo "$out" | grep -q "csharp:     ValidateTaxId" || fail cs
echo "$out" | grep -q "dart:       validateTaxId" || fail dart
bash "$N" ParseHTTPResponse --json | grep -q '"python":"parse_http_response"' || fail "acronym"
bash "$N" "tax-id" --json | grep -q '"type":"TaxId"' || fail kebab
rc=0; bash "$N" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 64 ] || fail "usage"
rc=0; bash "$N" 'a;b' >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 64 ] || fail "bad chars"
cat > "$d/good.json" <<'J'
[
  {"name": "valid", "input": "ABC", "expected": true},
  {"name": "bad", "input": "", "error": "INVALID_TAX_ID"}
]
J
bash "$V" "$d/good.json" || fail "good file"
cat > "$d/bad.json" <<'J'
[
  {"name": "a", "input": 1, "expected": 1},
  {"name": "a", "input": 2, "expected": 2},
  {"name": "b", "input": 3},
  {"name": "c", "input": 4, "expected": 1, "error": "X"}
]
J
rc=0; out=$(bash "$V" "$d/bad.json") || rc=$?
[ "$rc" -eq 1 ] || fail "bad exit"
echo "$out" | grep -q "duplicate-name" || fail dup
echo "$out" | grep -q "expected-xor-error" || fail xor
echo '{"a":1}' > "$d/obj.json"
rc=0; bash "$V" "$d/obj.json" >/dev/null || rc=$?; [ "$rc" -eq 1 ] || fail "not array"
rc=0; bash "$V" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 64 ] || fail "v usage"
echo "PASS war-polyglot-sdk"
