# Creating new skills

## 1. Scaffold

```bash
scripts/create-skill.sh my-skill                 # basic: one SKILL.md
scripts/create-skill.sh my-skill --template advanced   # references/, examples/, scripts/
```

This creates `skills/war-my-skill/` and fills the `name` field.

## 2. Write SKILL.md

```yaml
---
name: war-my-skill
description: What it does, and when Claude should use it (max 1024 characters).
---
```

Rules enforced by `scripts/validate-skill.sh`:

- `name`: at most 64 characters, lowercase letters, digits and hyphens, equal to the folder name.
- `name` must not contain `claude` or `anthropic` (reserved by the Agent Skills specification).
- `description` is present and at most 1024 characters.
- Optional fields: `license`, `metadata`, `compatibility`, `allowed-tools`.
- No secrets in any file of the skill.

Every skill in this repository starts with `war-`.

## 3. Keep it light (progressive disclosure)

Keep the body of `SKILL.md` short (about 200 lines). Move detail into `references/` and worked cases into `examples/`, and link to them from the body so Claude reads them only when needed. Helper scripts go in `scripts/`: bash, `set -euo pipefail`, `--help`, executable.

## 4. Validate, install, package

```bash
scripts/validate-skill.sh skills/war-my-skill
scripts/validate-all.sh
scripts/install-skill.sh my-skill --force
scripts/package-skill.sh skills/war-my-skill
```

## 5. Longer guides

The step-by-step guides live in the template repository: https://github.com/jmmana/Agent-Skill-Template/tree/main/docs
