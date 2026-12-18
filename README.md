<div align="center">

<img src="docs/assets/warskills-logo.svg" alt="WarSkills logo" width="360">

# WarSkills

**Ready-to-install Agent Skills for Claude Code. Spend fewer tokens, keep context clean.**

WarSkills is a growing collection of Agent Skills: small folders of instructions that Claude loads only when they are relevant. The first one, `war-token-optimizer`, routes each task to the cheapest model that does it well and keeps long searches out of your main context.

**English** · [Español](README.es.md)

[![validate-skills](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml/badge.svg)](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Skills: 1](https://img.shields.io/badge/skills-1-6d5ae6)
![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-orange)
[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-agentskills.io-green)](https://agentskills.io)

</div>

| Indicator | Value |
|---|---|
| Skills available | 1 |
| Categories | 1 (Cost & context) |
| Automatic validation | GitHub Actions on every PR |
| Local install | One command |
| License | Apache-2.0 |

## The problem

Every token costs money and fills the context window. By default a subagent usually inherits the main session's model, which is often the most expensive one, and a single repository search can dump dozens of files into the conversation. Costs and rate limits grow, and the context gets noisy.

## How it works

```mermaid
flowchart LR
    A[Developer request] --> B[war-token-optimizer]
    B --> C{What kind of task?}
    C -->|Find, read, check, mechanical edit| D[Haiku]
    C -->|Implement, fix, refactor, test| E[Sonnet]
    C -->|Short plan, final review, 2 failed tries| F[Opus]
    C -.->|Only with explicit approval| X[Fable]
    D & E & F --> G[Isolated subagent]
    G --> H[Compact summary]
    H --> I[Clean main context]
```

## Skill catalog

| Skill | Category | What it does | Status | Docs |
|---|---|---|---|---|
| `war-token-optimizer` | Cost & context | Picks Haiku, Sonnet or Opus per task (Fable only with explicit approval), delegates searches to isolated subagents, keeps the main context clean | v0.1.0 | [Skill](skills/war-token-optimizer/README.md) · [Routing](docs/model-routing.md) · [Catalog](docs/skill-catalog.md) |

## Quick start

```bash
git clone https://github.com/jmmana/WarSkills.git
cd WarSkills

scripts/install-skill.sh token-optimizer      # install one skill
scripts/install-skill.sh --all                # install all skills
scripts/install-skill.sh --all --project      # into ./.claude/skills of the current project
```

- **Manual copy:** `cp -R skills/war-token-optimizer ~/.claude/skills/`
- **Other Agent Skills tools:** `scripts/install-skill.sh --all --target /path/to/skills`
- **claude.ai:** `scripts/package-skill.sh skills/war-token-optimizer`, then upload `dist/war-token-optimizer.zip`.

More options in [docs/installation.md](docs/installation.md).

## Using war-token-optimizer

Example prompt:

> Add pagination to the /users endpoint with tests.

What Claude does: a cheap Haiku subagent finds the relevant files and returns a short map, Sonnet implements the change, and Haiku runs the affected tests and summarizes failures. Your main context only sees the summaries. Opus is reserved for short steps such as one planning pass or a final review.

The bundled helper is a hint, not an authority:

```console
$ skills/war-token-optimizer/scripts/classify-task.sh "Add pagination to the users endpoint with tests"
sonnet  reason: implementation work (default tier)
```

## Diagrams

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

Contribution pipeline:

```mermaid
flowchart LR
    A[create-skill.sh] --> B[validate-skill.sh]
    B --> C[package-skill.sh]
    C --> D[install-skill.sh]
```

## Repository architecture

```text
WarSkills/
├── skills/war-token-optimizer/   SKILL.md, references/, examples/, scripts/
├── templates/                    basic-skill, advanced-skill, plugin-skill
├── scripts/                      create, validate, validate-all, install, package
├── docs/                         installation, catalog, routing, authoring, contributing
├── .github/workflows/            validate-skills.yml
└── README.md, README.es.md, LICENSE, NOTICE, CHANGELOG.md, ...
```

## Roadmap

- [x] v0.1.0 `war-token-optimizer`
- [ ] Claude Code plugin marketplace manifest
- [ ] Install through the open `skills` CLI
- [ ] Measured token benchmarks
- [ ] More skills (ideas: PR review on a budget, release notes, test triage)
- [x] Spanish README

## Security

Report vulnerabilities privately through the Security tab ("Report a vulnerability"). See [SECURITY.md](SECURITY.md).

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/contributing.md](docs/contributing.md). New skills: [docs/creating-new-skills.md](docs/creating-new-skills.md).

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

## Related

[Agent-Skill-Template](https://github.com/jmmana/Agent-Skill-Template): a template and guides for building your own Agent Skills.

## Credits

Created by [Juan Manuel Castillo Pinto](https://github.com/jmmana).
