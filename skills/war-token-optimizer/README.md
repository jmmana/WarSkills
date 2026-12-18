# war-token-optimizer

An Agent Skill for Claude Code that cuts token spend. It routes each task to the cheapest model that does it well (Haiku, Sonnet, Opus; Fable only with explicit user approval), pushes searches and bulk reads into isolated subagents that return compact summaries, and keeps the main context clean.

## What it does

- Gives Claude a routing table: which tier fits which kind of work.
- Enforces habits: pass `model` explicitly, write bounded briefs, cap report size, cap parallelism, checkpoint long jobs.
- Ships `scripts/classify-task.sh`, a keyword hint that suggests a model for a task description (a hint, not an authority).

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-token-optimizer            # ~/.claude/skills
scripts/install-skill.sh war-token-optimizer --project  # ./.claude/skills
```

Or copy the folder by hand into `~/.claude/skills/war-token-optimizer/` (personal) or `.claude/skills/war-token-optimizer/` (project).

## Usage

Claude loads the skill when you plan multi-step work, launch subagents, pick a model, explore a large repository, or mention token cost or usage limits. Example prompt:

> Explore how authentication works in this repo, then add rate limiting to the login endpoint. Keep token use low.

Try the classifier directly:

```bash
skills/war-token-optimizer/scripts/classify-task.sh "Fix the typo in README"
skills/war-token-optimizer/scripts/classify-task.sh --json "Design the plugin architecture"
```

## File map

| Path | Purpose |
|---|---|
| `SKILL.md` | Routing table, core rules, workflow (loaded when relevant) |
| `references/model-routing.md` | Choosing and escalating models |
| `references/token-efficiency.md` | Habits that cut spend |
| `references/context-management.md` | Keeping the main context small |
| `references/subagents.md` | Briefs, custom agents, optional guard hook |
| `examples/` | Four worked requests with real classifier output |
| `scripts/classify-task.sh` | Keyword hint for a model |

Savings depend on your work; this skill makes no measured claims.

License: Apache-2.0. Author: [Juan Manuel Castillo Pinto](https://github.com/jmmana).
