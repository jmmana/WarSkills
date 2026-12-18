# war-file-splitter

An Agent Skill that splits large source files by purpose into small single-responsibility files without breaking the public API. It finds oversized files, plans the split, moves one piece at a time, keeps re-exports, updates imports and runs only the affected tests.

## What it does

- Five rules: split by purpose, keep the entry point stable, move before improving, one piece per commit, verify after each move.
- A seven-step workflow with stop conditions for circular imports and logic edits.
- Ships `scripts/find-large-files.sh`, which lists files over a line limit with their number of top-level definitions (TS/JS, Python, C#, Dart).

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-file-splitter            # ~/.claude/skills
scripts/install-skill.sh war-file-splitter --project  # ./.claude/skills
```

## Usage

Claude loads the skill when a file is too long, mixes responsibilities, is hard to review, or when you ask to split or modularize code. Example prompt:

> `src/utils.ts` is 400 lines and does too much. Split it by purpose without breaking imports.

Run the finder directly:

```bash
skills/war-file-splitter/scripts/find-large-files.sh --max-lines 200 --top 10 src/
```

## File map

| Path | Purpose |
|---|---|
| `SKILL.md` | Rules, workflow, stop conditions |
| `references/split-patterns.md` | Re-export patterns per language |
| `references/safe-move-checklist.md` | Before, during and after a move |
| `examples/split-a-utils-file.md` | A worked example |
| `scripts/find-large-files.sh` | Lists oversized files |
