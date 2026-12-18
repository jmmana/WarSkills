# Installation

WarSkills skills are plain folders with a `SKILL.md`. Claude loads only each skill's `name` and `description` at start and reads the body when the skill is relevant.

Clone first:

```bash
git clone https://github.com/jmmana/WarSkills.git
cd WarSkills
```

## Install one skill

```bash
scripts/install-skill.sh token-optimizer
```

The `war-` prefix is added if missing. The default target is `~/.claude/skills` (personal: available in every project).

## Install all skills

```bash
scripts/install-skill.sh --all
```

## Project-level install

```bash
scripts/install-skill.sh --all --project
```

Installs into `./.claude/skills` of the current directory, so the skills travel with that repository.

## Options

| Option | Effect |
|---|---|
| `--project` | Target `./.claude/skills` |
| `--target DIR` | Target any directory (other Agent Skills tools) |
| `--force` | Overwrite an installed skill (otherwise the script refuses) |

## Manual copy

```bash
cp -R skills/war-token-optimizer ~/.claude/skills/
```

## Other Agent Skills tools

Any tool that follows the open [Agent Skills](https://agentskills.io) format can read these folders:

```bash
scripts/install-skill.sh --all --target /path/to/that/tool/skills
```

## claude.ai upload

```bash
scripts/package-skill.sh skills/war-token-optimizer
```

This creates `dist/war-token-optimizer.zip` with the skill folder at the zip root. Upload it in the skills settings of claude.ai.

## Verify

Start Claude Code and ask for work that matches a skill (for example "plan this multi-step task and pick cheap models"). Update by pulling the repository and re-running the install with `--force`.
