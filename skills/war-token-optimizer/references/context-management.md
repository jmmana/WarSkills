# Context management

The main context is shared by every later step. Keep it for decisions, not raw material.

## What belongs in the main context

- The user's request and constraints.
- Compact subagent reports and the decisions taken from them.
- Files you are editing right now.

## What does not

- Search results and file dumps from exploration (a Haiku subagent reads them and reports a map).
- Full test or build logs (summarize them).
- Old attempts that were abandoned.

## Commands

- `/clear`: start fresh between unrelated tasks. Cheaper than carrying stale context.
- `/compact [instructions]`: condense a long session. Give a focus hint, for example `/compact keep the plan, the list of changed files and open issues`.
- `/cost`: check usage.

## Patterns

- **Isolate bulk reading.** Delegate it; keep only the summary.
- **Externalize state.** Write the plan and progress to files (`PLAN.md`, `PROGRESS.md`). After `/clear` or a crash, a fresh session reads them and resumes.
- **Checkpoint.** One local commit per finished piece, so work survives a closed session.
- **Reset on topic change.** New task, new context.
