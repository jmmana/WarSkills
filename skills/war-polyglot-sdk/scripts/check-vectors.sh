#!/usr/bin/env bash
# check-vectors.sh: validate a shared test-vector JSON file.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  check-vectors.sh <vectors.json>

Checks (needs python3, standard library only): the file is a top-level JSON
array; every item is an object with a unique string "name", an "input", and
exactly one of "expected" or "error".

Findings are printed as file:line: rule: message.

Exit codes: 0 clean, 1 findings, 64 usage error.
USAGE
}

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  "") usage >&2; exit 64 ;;
esac
[ $# -eq 1 ] || { usage >&2; exit 64; }
[ -f "$1" ] || { echo "check-vectors.sh: file not found: $1" >&2; exit 64; }
command -v python3 >/dev/null 2>&1 || { echo "check-vectors.sh: python3 not found" >&2; exit 64; }

python3 - "$1" <<'PY'
import json, sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
findings = []
def add(line, rule, msg):
    findings.append(f"{path}:{line}: {rule}: {msg}")
try:
    data = json.loads(text)
except json.JSONDecodeError as e:
    print(f"{path}:{e.lineno}: invalid-json: {e.msg}")
    sys.exit(1)
if not isinstance(data, list):
    add(1, "not-array", "top level must be an array")
else:
    seen = set()
    for i, item in enumerate(data):
        if not isinstance(item, dict):
            add(1, "not-object", f"item {i} is not an object"); continue
        name = item.get("name")
        line = 1
        if isinstance(name, str):
            idx = text.find(json.dumps(name))
            if idx >= 0:
                line = text.count("\n", 0, idx) + 1
        if not isinstance(name, str) or not name:
            add(line, "missing-name", f"item {i} needs a non-empty string name")
        elif name in seen:
            add(line, "duplicate-name", f"name '{name}' is used twice")
        else:
            seen.add(name)
        if "input" not in item:
            add(line, "missing-input", f"item {i} has no input")
        has_e, has_x = "expected" in item, "error" in item
        if has_e == has_x:
            add(line, "expected-xor-error", f"item {i} needs exactly one of expected or error")
for f in findings:
    print(f)
sys.exit(1 if findings else 0)
PY
