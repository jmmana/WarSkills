# war-naming

An Agent Skill that applies one strict naming standard to files, functions, variables, booleans and constants in TypeScript/JavaScript, Python, C# and Dart. It checks only new or changed code, so legacy code never blocks work.

## What it does

- Gives Claude ten naming rules: verb + object functions, full words, boolean questions, per-language constants and private members, feature files named after their option, one-line doc comments, stable public names.
- Ships `scripts/check-names.sh`, a regex-based checker for the diff (files and lines changed against a base ref, plus untracked files).

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-naming            # ~/.claude/skills
scripts/install-skill.sh war-naming --project  # ./.claude/skills
```

## Usage

Claude loads the skill when you create or rename things, review a diff for naming, or ask how to name something. Example prompt:

> Review this branch for naming problems and fix them.

Run the checker directly:

```bash
skills/war-naming/scripts/check-names.sh --base main
skills/war-naming/scripts/check-names.sh --strict src/
```

## File map

| Path | Purpose |
|---|---|
| `SKILL.md` | Rules, workflow, checklist |
| `references/rules.md` | Each rule with its reason |
| `references/languages.md` | Per-language table |
| `references/approved-verbs.md` | Approved verbs (read by the script) and verbs to avoid |
| `examples/review-a-diff.md` | Before and after renames |
| `scripts/check-names.sh` | Checks changed code, output `file:line: rule: message` |
