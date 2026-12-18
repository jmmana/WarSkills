# war-readme

An Agent Skill for Claude Code that writes and audits project READMEs to one clean standard: hero and tagline, a few real badges, install on the first screen, measured numbers only, deep content in `docs/`, and an English/Spanish pair kept in sync.

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-readme
```

## Usage

Ask: "Rewrite this README so it is cleaner" or "Add a Spanish README". Audit one directly:

```bash
skills/war-readme/scripts/check-readme.sh README.md
```

Output is `file:line: rule: message`. Exit 0 clean, 1 findings, 64 usage error.

## Files

| Path | Purpose |
|---|---|
| `SKILL.md` | Rules, workflow, checklist |
| `scripts/check-readme.sh` | README audit |
| `references/readme-standard.md` | Section-by-section standard |
| `references/bilingual.md` | English/Spanish pair rules |
| `assets/README.template.md` | Fill-in template |
| `examples/before-after.md` | Before and after |
