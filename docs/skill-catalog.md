# Skill catalog

| Skill | Category | What it does | Status | Docs |
|---|---|---|---|---|
| `war-token-optimizer` | Cost & context | Routes tasks to Haiku, Sonnet or Opus (Fable only with explicit approval), delegates bulk reads to subagents, keeps the main context clean | Available (v0.1.0) | [README](../skills/war-token-optimizer/README.md) |

## How skills are added

Every skill lives in `skills/war-<name>/` and its folder name equals the `name` in `SKILL.md`. Names are lowercase letters, digits and hyphens, and never contain `claude` or `anthropic`. Create one with `scripts/create-skill.sh`, check it with `scripts/validate-skill.sh`, and add a row to this table in the same pull request. See [creating-new-skills.md](creating-new-skills.md) and [contributing.md](contributing.md).
