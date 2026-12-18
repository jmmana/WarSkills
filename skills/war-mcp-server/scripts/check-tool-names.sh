#!/usr/bin/env bash
# check-tool-names.sh: lint the tools of an MCP tools/list result.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  check-tool-names.sh <tools.json>
  cat tools.json | check-tool-names.sh -

Reads the JSON of a tools/list result: {"tools":[{"name","description","inputSchema"}]}
(a bare array of tools is also accepted). Needs python3 (standard library only).

Errors:
  bad-name         name does not match ^[a-z][a-z0-9_]*$
  unknown-verb     name does not start with a known verb
  duplicate-name   name used twice
  bad-description  description missing or not 20-1024 characters
  bad-schema       inputSchema.type is not "object" or has no properties
Warnings (do not change the exit code):
  open-schema      additionalProperties is not false

Known verbs: get list search read find fetch query count describe check
validate create add update set delete remove write send run start stop
cancel export import convert generate

Findings are printed as file:line: rule: message.
Exit codes: 0 clean (warnings allowed), 1 errors found, 64 usage error.
USAGE
}

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  "") usage >&2; exit 64 ;;
esac
[ $# -eq 1 ] || { usage >&2; exit 64; }
if [ "$1" != "-" ] && [ ! -f "$1" ]; then echo "check-tool-names.sh: file not found: $1" >&2; exit 64; fi
command -v python3 >/dev/null 2>&1 || { echo "check-tool-names.sh: python3 not found" >&2; exit 64; }

python3 -c '
import json, re, sys
path = sys.argv[1]
label = "stdin" if path == "-" else path
text = sys.stdin.read() if path == "-" else open(path, encoding="utf-8").read()
VERBS = set("get list search read find fetch query count describe check validate create add update set delete remove write send run start stop cancel export import convert generate".split())
try:
    data = json.loads(text)
except json.JSONDecodeError as e:
    print(f"{label}:{e.lineno}: invalid-json: {e.msg}"); sys.exit(1)
tools = data.get("tools") if isinstance(data, dict) else data
if not isinstance(tools, list):
    print(f"{label}:1: bad-input: expected {{\"tools\": [...]}} or an array"); sys.exit(1)
errors = 0
def line_of(name):
    i = text.find(json.dumps(name))
    return text.count("\n", 0, i) + 1 if i >= 0 else 1
seen = set()
for n, t in enumerate(tools):
    if not isinstance(t, dict):
        print(f"{label}:1: bad-input: tool {n} is not an object"); errors += 1; continue
    name = t.get("name")
    ln = line_of(name) if isinstance(name, str) else 1
    def err(rule, msg):
        global errors
        errors += 1
        print(f"{label}:{ln}: {rule}: {msg}")
    if not isinstance(name, str) or not re.fullmatch(r"[a-z][a-z0-9_]*", name):
        err("bad-name", f"tool {n}: name must match ^[a-z][a-z0-9_]*$"); continue
    if name in seen: err("duplicate-name", f"{name} is used twice")
    seen.add(name)
    if name.split("_")[0] not in VERBS:
        err("unknown-verb", f"{name}: start with a verb such as get_, list_, search_, create_")
    d = t.get("description")
    if not isinstance(d, str) or not 20 <= len(d) <= 1024:
        err("bad-description", f"{name}: description must be 20-1024 characters")
    s = t.get("inputSchema")
    if not isinstance(s, dict) or s.get("type") != "object" or not isinstance(s.get("properties"), dict):
        err("bad-schema", f"{name}: inputSchema must be type object with properties")
    elif s.get("additionalProperties") is not False:
        print(f"{label}:{ln}: open-schema: warning: {name}: set additionalProperties to false")
sys.exit(1 if errors else 0)
' "$1"
