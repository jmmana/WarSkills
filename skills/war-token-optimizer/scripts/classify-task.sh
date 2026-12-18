#!/usr/bin/env bash
# classify-task.sh: suggest a Claude model tier for a task description.
# A keyword heuristic: a hint, not an authority.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  classify-task.sh [--json] "task description"
  echo "task description" | classify-task.sh [--json]

Suggests haiku, sonnet or opus for a task with a case-insensitive keyword
heuristic: Opus phrases first, then Haiku signals, otherwise Sonnet.
It is a hint, not an authority: use your own judgment.

Fable is never auto-selected. It needs explicit user approval.

Options:
  --json    print {"model":...,"tier":...,"reason":...}
  -h, --help  show this help

Exit codes: 0 success, 64 usage error.
USAGE
}

json=0
task=""
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --json) json=1; shift ;;
    --) shift; task="${task:+$task }$*"; break ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) task="${task:+$task }$1"; shift ;;
  esac
done

if [ -z "$task" ] && [ ! -t 0 ]; then
  task=$(cat)
fi
if [ -z "${task//[[:space:]]/}" ]; then
  echo "Error: no task description given." >&2
  usage >&2
  exit 64
fi

lower=$(printf '%s' "$task" | tr '[:upper:]' '[:lower:]')

opus_re='architecture|design (the|a|an) |trade-?offs?|plan the|migration strategy|root cause|failed twice|security review|threat model|final review'
haiku_re='(^|[^a-z])(find|search|grep|list|locate|explore|summari[sz]e|read|count|check|lint|typo|rename|format|bump|move|where|explain|understand|overview|map)([^a-z]|$)|how (does|do|is)|what does|where is|run (the |all |affected )?tests'

if printf '%s' "$lower" | grep -Eq "$opus_re"; then
  model=opus; tier=3; reason="planning, review or hard trade-off (short, bounded step)"
elif printf '%s' "$lower" | grep -Eq "$haiku_re"; then
  model=haiku; tier=1; reason="search, read, check or mechanical work"
else
  model=sonnet; tier=2; reason="implementation work (default tier)"
fi

if [ "$json" -eq 1 ]; then
  printf '{"model":"%s","tier":%s,"reason":"%s"}\n' "$model" "$tier" "$reason"
else
  printf '%s  reason: %s\n' "$model" "$reason"
fi
