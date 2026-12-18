# war-token-optimizer

An Agent Skill for Claude Code that cuts token spend. It routes each task to the cheapest model that does it well (Haiku, Sonnet, Opus; Fable only with explicit user approval), pushes searches and bulk reads into isolated subagents that return compact summaries, and keeps the main context clean.

## What it does

- Gives Claude a routing table: which tier fits which kind of work.
- Enforces habits: pass `model` explicitly, write bounded briefs, cap report size, cap parallelism, checkpoint long jobs.
- Ships `scripts/classify-task.sh`, a keyword hint that suggests a model for a task description (a hint, not an authority).

## How it works

```mermaid
flowchart LR
    A["Developer request"] --> B["war-token-optimizer"]
    B --> C{"What kind of task?"}
    C -->|"Find, read, check, mechanical edit"| D["Haiku"]
    C -->|"Implement, fix, refactor, test"| E["Sonnet"]
    C -->|"Short plan, final review, 2 failed tries"| F["Opus"]
    C -.->|"Only with explicit approval"| X["Fable"]
    D & E & F --> G["Isolated subagent"]
    G --> H["Compact summary"]
    H --> I["Clean main context"]
```

Delegation:

```mermaid
sequenceDiagram
    participant U as You
    participant M as Main thread
    participant H as Haiku subagent
    participant S as Sonnet subagent
    U->>M: Request
    M->>H: Brief (model: haiku)
    H-->>M: Compact report
    M->>S: Brief (model: sonnet)
    S-->>M: Compact report
    M-->>U: Result
```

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

Another example. Prompt:

> Add pagination to the /users endpoint with tests.

What Claude does: a cheap Haiku subagent finds the relevant files and returns a short map, Sonnet implements the change, and Haiku runs the affected tests and summarizes failures. Your main context only sees the summaries. Opus is reserved for short steps such as one planning pass or a final review.

The classifier is a hint, not an authority:

```console
$ skills/war-token-optimizer/scripts/classify-task.sh "Add pagination to the users endpoint with tests"
sonnet  reason: implementation work (default tier)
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
