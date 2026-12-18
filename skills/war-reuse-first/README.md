# war-reuse-first

An Agent Skill that stops duplicate code. Before Claude writes a new function it searches the function catalog and the codebase for one that already does the job, then reuses it, extends it without breaking callers, or creates a shared one and documents it in a generated catalog.

## What it does

- Teaches a five-step workflow: name the need, search, decide (reuse, extend, create), document, reject duplicates in review.
- Ships `scripts/find-similar.sh`, which ranks existing functions by token overlap with a "verb object" query (TS/JS, Python, C#, Dart).
- Ships `scripts/build-catalog.sh`, which writes a Markdown catalog with each function's one-line doc and a used-by count.

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-reuse-first            # ~/.claude/skills
scripts/install-skill.sh war-reuse-first --project  # ./.claude/skills
```

## Usage

Claude loads the skill before you add a helper or utility, when a pull request may contain duplicates, or when you build a function catalog. Example prompt:

> Add a function that formats an invoice date. Check for an existing one first.

Run the scripts directly:

```bash
skills/war-reuse-first/scripts/find-similar.sh "format date" src/ --top 5
skills/war-reuse-first/scripts/build-catalog.sh src/ --out CATALOG.md
```

## File map

| Path | Purpose |
|---|---|
| `SKILL.md` | Workflow, rules, checklist |
| `references/decision-guide.md` | Reuse vs extend vs create, safe extension |
| `references/catalog-format.md` | Catalog columns, what is skipped, keeping it fresh |
| `examples/duplicate-caught.md` | A worked example |
| `scripts/find-similar.sh` | Ranked search for similar functions |
| `scripts/build-catalog.sh` | Generates the function catalog |
