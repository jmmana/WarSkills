# Subagents

How to launch them cheaply and safely. Rules are summarized in [SKILL.md](../SKILL.md); this page has the mechanics.

## Launching

The Agent tool (older name: Task) launches a subagent and accepts a `model` parameter: `haiku`, `sonnet` or `opus`. Always set it. Without it the subagent usually inherits the main session's model unless its agent definition sets one.

The env var `CLAUDE_CODE_SUBAGENT_MODEL` sets a default model for subagents, a useful safety net, but an explicit `model` per launch is clearer.

## Custom subagents

Define reusable ones in `.claude/agents/<name>.md` with YAML frontmatter:

```markdown
---
name: repo-scout
description: Finds code and reports a compact map. Use for exploration.
tools: Read, Grep, Glob
model: haiku
---
Search with grep first, read line ranges only, and report at most 15 lines:
files, one-line purpose each, open questions.
```

`model` accepts `haiku`, `sonnet`, `opus` or `inherit`.

## Briefs

A subagent knows only what the brief says. Include goal, narrow scope, what is ruled out, starting files, token rules and a report format with a size cap. See the skeleton in SKILL.md.

## Reports

Ask for conclusions: result, files changed, open issues. Treat the report as a claim and verify what matters (a quick diff or test run) before building on it.

## Parallelism

Run at most about 3 at once to stay under rate limits. Give parallel agents disjoint scopes so they do not edit the same files.

## Long jobs

Require a `PROGRESS.md`, early partial outputs and one local commit per finished piece. A closed session then loses nothing.

## Optional: guard hook

If you want a hard stop when a launch forgets `model`, add a PreToolUse hook. It receives JSON on stdin (`tool_name`, `tool_input`); exit code 2 blocks the call and sends stderr back to Claude. This is optional and needs `jq`.

`~/.claude/hooks/require-subagent-model.sh` (make it executable):

```bash
#!/usr/bin/env bash
# PreToolUse guard: block subagent launches that do not pass a model.
set -euo pipefail
input=$(cat)
model=$(printf '%s' "$input" | jq -r '.tool_input.model // empty')
if [ -z "$model" ]; then
  echo "Pass model explicitly (haiku, sonnet or opus) when launching a subagent." >&2
  exit 2
fi
```

In `settings.json`:

```json
{ "hooks": { "PreToolUse": [ { "matcher": "Agent|Task", "hooks": [ { "type": "command", "command": "~/.claude/hooks/require-subagent-model.sh" } ] } ] } }
```

Note: an agent definition that sets its own `model` can still be blocked by this hook if the launch omits the parameter; adjust the script if that matters to you.
