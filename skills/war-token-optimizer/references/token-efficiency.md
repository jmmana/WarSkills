# Token efficiency habits

Where tokens go, and how to spend fewer. Model choice is covered in [model-routing.md](model-routing.md).

## Read less

- Search first (`grep`, file-name search), then read the matching line range. Whole-file reads are for files you will edit.
- Do not re-read a file already in context. Do not re-open a decision already made.
- Ask for the part you need: a function, a section, the last 50 lines of a log.

## Output less

- Run only the affected tests, not the whole suite, until the final check.
- Summarize logs: failing test names and the first error, not the full trace.
- Cap report size in every brief (for example at most 15 lines).
- Prefer a diff or a file path over pasting content back.

## Think once

- Write a decision down (a plan file, a `PROGRESS.md`) so it is not re-derived after a context reset.
- Keep requests specific: a narrow goal beats an open exploration.

## Delegate selectively

- Delegate work that would read many files or produce long output. Do small known edits directly, since a subagent has a fixed start-up cost.
- Pass `model` explicitly on every launch.
- Cap parallelism at about 3 subagents.

## Check your spend

`/cost` shows usage for the session. Compare before and after changing a habit; any savings are specific to your workload.
