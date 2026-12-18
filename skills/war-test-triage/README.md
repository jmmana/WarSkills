# war-test-triage

An Agent Skill that runs only the tests affected by a change and turns long test output into a short failure summary with the likely cause and the smallest fix. It covers Vitest, Jest, pytest, dotnet test and flutter test.

## What it does

- Five rules: affected tests first, summaries of at most 15 lines, flaky means re-run 3 times and quarantine (never delete), no silently weakened assertions, no pasted logs.
- A seven-step loop: find, run, summarize, diagnose, fix, report, full suite once before the pull request.
- Ships `scripts/affected-tests.sh` (changed sources to existing test files by naming convention) and `scripts/summarize-log.sh` (failing tests, error lines and `file:line` locations, deduplicated and capped).

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-test-triage            # ~/.claude/skills
scripts/install-skill.sh war-test-triage --project  # ./.claude/skills
```

## Usage

Claude loads the skill after editing code, when tests or CI fail, when test output is too long, or when a test looks flaky. Example prompt:

> CI is red. Find out why with as little output as possible.

Run the scripts directly:

```bash
skills/war-test-triage/scripts/affected-tests.sh --base main
npx vitest run src/foo.test.ts 2>&1 | skills/war-test-triage/scripts/summarize-log.sh - --max 10
```

## File map

| Path | Purpose |
|---|---|
| `SKILL.md` | Rules, workflow, checklist |
| `references/runners.md` | Single-file and single-test commands per runner |
| `references/flaky-tests.md` | Detect, quarantine, fix |
| `examples/red-ci.md` | A red CI run, step by step |
| `scripts/affected-tests.sh` | Maps changes to test files |
| `scripts/summarize-log.sh` | Shrinks test output |
