---
name: war-token-optimizer
description: Cuts token spend in Claude Code by routing each task to the cheapest model that does it well (Haiku, Sonnet, Opus; Fable only with explicit user approval), delegating searches and bulk reads to isolated subagents that return compact summaries, and keeping the main context clean. Use when planning multi-step work, launching subagents, choosing a model, exploring a large repository, or when the user mentions token cost, usage limits, context size or cheaper models.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Token Optimizer

Route every piece of work to the cheapest model that does it well, keep bulk reading out of the main context, and make subagents return conclusions instead of dumps.

## Routing table

| Tier | Model | Use for | Never for |
|---|---|---|---|
| 1 | Haiku | Explore and search a repo; read and summarize files or logs; run tests, linters and checks and summarize failures; mechanical edits (rename, move, format, bump versions); classify or triage | Design decisions, subtle bugs |
| 2 | Sonnet | Default worker: implement features, fix bugs, refactor, write tests and docs, multi-file changes | (default tier) |
| 3 | Opus | Short, bounded steps only: one planning pass that writes a plan file; one final review before a PR that touches core code or a public API; a step Sonnet failed twice; hard trade-offs with no clear answer | Long-running implementation, searches, mechanical work |
| 4 | Fable | Only when the user explicitly approves it (for example a critical security review) | Anything without that approval |

Not sure which tier? Run `scripts/classify-task.sh "task description"`. It is a keyword hint, not an authority, and it never returns Fable.

## Core rules

1. Pick the cheapest tier that does the job well. Escalate on evidence (a failure, real ambiguity) and step back down right after: plan with Opus, implement with Sonnet, verify with Haiku.
2. Always pass `model` explicitly when launching a subagent. Without it the subagent usually inherits the main session's model (unless its agent definition sets one), and that is often the most expensive one.
3. A one-line edit with a known target is cheaper done directly than delegated: a subagent has a fixed start-up cost (brief plus its own context). Delegate when the work would read many files or produce long output.
4. The main thread orchestrates: it writes briefs, reads compact reports and decides.
5. Every brief has: goal; narrow scope (one file or component per run when piloting); what is ruled out; files to start from; token rules (search with grep, read line ranges, no whole-file dumps, run only the affected tests, summarize logs); a report format with a size cap (for example at most 15 lines: result, files changed, open issues).
6. Subagents return conclusions, not dumps. The main context keeps only the summary.
7. Cap parallelism (default: at most 3 subagents at once) to stay under rate limits.
8. Long-running agents checkpoint: a `PROGRESS.md` (done, current step, next steps, decisions), partial outputs written early, one local commit per finished piece, so a closed session loses nothing.
9. Do not re-read what is already in context, and do not re-derive decisions already made.
10. Routine sessions run the main session on Sonnet (`/model sonnet`); use `opusplan` for Opus while planning and Sonnet while executing.
11. Clear context between unrelated tasks (`/clear`) and compact long sessions (`/compact` with a focus hint).

## Workflow

1. **Size the task.** Known one-line target? Do it directly (rule 3). Otherwise continue.
2. **Classify.** Use the routing table, or run `scripts/classify-task.sh` for a hint. Split mixed work into steps, each with its own tier.
3. **Write the brief.** Goal, narrow scope, ruled-out items, starting files, token rules, report format with a size cap (rule 5).
4. **Launch with `model` set.** At most 3 at once. Long jobs get a `PROGRESS.md` and local commits (rule 8).
5. **Read the summary, decide, step down.** Keep only the compact report in context, verify claims that matter, then return to Sonnet or Haiku for the next step.

## Brief skeleton

```
Goal: <one sentence>
Scope: <one file or component>
Ruled out: <what not to touch or revisit>
Start from: <paths>
Token rules: grep before reading, read line ranges, no whole-file dumps,
  run only affected tests, summarize logs.
Report: at most 15 lines: result, files changed, open issues.
```

## Go deeper

- [references/model-routing.md](references/model-routing.md): how to choose and escalate, with signals per tier.
- [references/token-efficiency.md](references/token-efficiency.md): habits that cut spend.
- [references/context-management.md](references/context-management.md): `/clear`, `/compact`, what stays in context.
- [references/subagents.md](references/subagents.md): briefs, custom agents, parallelism, optional guard hook.
- Worked examples: [trivial](examples/trivial-task.md), [implementation](examples/implementation-task.md), [architecture](examples/architecture-task.md), [repository exploration](examples/repository-exploration.md).
