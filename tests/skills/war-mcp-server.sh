#!/usr/bin/env bash
# Smoke test for war-mcp-server.
set -euo pipefail
C=skills/war-mcp-server/scripts/check-tool-names.sh
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail() { echo "FAIL war-mcp-server: $1" >&2; exit 1; }
bash "$C" --help >/dev/null || fail help
cat > "$d/good.json" <<'J'
{"tools":[
 {"name":"get_order","description":"Return one order by its id, read-only.",
  "inputSchema":{"type":"object","properties":{"id":{"type":"string"}},"additionalProperties":false}},
 {"name":"list_orders","description":"List orders, newest first, with a limit.",
  "inputSchema":{"type":"object","properties":{"limit":{"type":"integer"}}}}
]}
J
out=$(bash "$C" "$d/good.json") || fail "good file"
echo "$out" | grep -q "open-schema" || fail "warning missing"
cat "$d/good.json" | bash "$C" - >/dev/null || fail stdin
cat > "$d/bad.json" <<'J'
{"tools":[
 {"name":"GetOrder","description":"Return one order by its id.","inputSchema":{"type":"object","properties":{}}},
 {"name":"order_get","description":"Return one order by its id.","inputSchema":{"type":"object","properties":{}}},
 {"name":"get_x","description":"short","inputSchema":{"type":"string"}}
]}
J
rc=0; out=$(bash "$C" "$d/bad.json") || rc=$?
[ "$rc" -eq 1 ] || fail "bad exit"
for r in bad-name unknown-verb bad-description bad-schema; do echo "$out" | grep -q "$r" || fail "$r"; done
rc=0; bash "$C" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 64 ] || fail usage
rc=0; bash "$C" "$d/none.json" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 64 ] || fail missing
echo "PASS war-mcp-server"
