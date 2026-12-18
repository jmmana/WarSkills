# Example: architecture task

## Request

> Design a plugin system for the CLI

## Classification

```
$ scripts/classify-task.sh "Design a plugin system for the CLI"
opus  reason: planning, review or hard trade-off (short, bounded step)
```

## Plan

| Step | Model | Job |
|---|---|---|
| 1 | Opus | One bounded planning pass that writes `PLAN.md` |
| 2 | Sonnet | Implement the plan step by step, one local commit per step |
| 3 | Haiku | Run affected checks after each step |
| 4 | Opus | One final review before the PR that changes the public API |

Step 1 brief (excerpt):

```
model: opus
Goal: design a plugin system for the CLI and write PLAN.md.
Scope: planning only, no implementation.
Start from: src/cli/index.ts, src/cli/commands/.
Report: PLAN.md with numbered steps, each small enough for one Sonnet run,
  plus the public API surface and open questions. Reply in at most 10 lines.
```

## What comes back

```
PLAN.md written: 6 steps (plugin interface, loader, registry, config, docs, tests).
Public API: Plugin interface, register(), PluginContext.
Open question: sandbox third-party plugins? Deferred to a later version.
```

## Why it saves tokens

Opus runs twice, briefly, where its judgment matters. The long implementation runs on Sonnet from a written plan, so nothing is re-derived, and a fresh session can resume from `PLAN.md`.
