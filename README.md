<div align="center">

<img src="docs/assets/warskills-logo.svg" alt="WarSkills logo" width="360">

# WarSkills

**Ready-to-install Agent Skills for developers: cleaner code, safer releases, lower token cost.**

WarSkills is a growing collection of Agent Skills: small folders of instructions that Claude loads only when they are relevant. Each skill is short, tested and ready to install.

**English** · [Español](README.es.md)

[![validate-skills](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml/badge.svg)](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Skills: 11](https://img.shields.io/badge/skills-11-6d5ae6)
![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-orange)
[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-agentskills.io-green)](https://agentskills.io)

</div>

## Skills

### Code quality

| Skill | What it does |
|---|---|
| [war-naming](skills/war-naming/) | Strict language-aware naming standard for files, functions, variables and booleans, checked on changed code only. |
| [war-file-splitter](skills/war-file-splitter/) | Splits large files by purpose into small modules while keeping the public API stable. |
| [war-reuse-first](skills/war-reuse-first/) | Searches for existing functions before writing new ones and generates a function catalog. |
| [war-test-triage](skills/war-test-triage/) | Runs only affected tests and summarizes failing output into a short cause and fix. |

### Shipping

| Skill | What it does |
|---|---|
| [war-public-ready](skills/war-public-ready/) | Scans a repo for secrets, personal data, home paths and missing files before going public. |
| [war-readme](skills/war-readme/) | Writes and audits clean READMEs with an English/Spanish pair kept in sync. |
| [war-release](skills/war-release/) | Bumps versions across manifests, writes changelog, tags and publishes from CI. |

### Architecture & performance

| Skill | What it does |
|---|---|
| [war-mcp-server](skills/war-mcp-server/) | Builds and reviews safe MCP servers: strict schemas, limits, Inspector tests, registry publishing. |
| [war-polyglot-sdk](skills/war-polyglot-sdk/) | Keeps one SDK consistent across Python, TypeScript, .NET and Dart with shared test vectors. |
| [war-size-budget](skills/war-size-budget/) | Measures first-load gzip size and enforces a size budget in CI. |

### Cost & context

| Skill | What it does |
|---|---|
| [war-token-optimizer](skills/war-token-optimizer/) | Routes each task to the cheapest model that does it well (Haiku, Sonnet or Opus; Fable only with explicit approval) and keeps the main context clean. |

Full catalog with scripts and docs: [docs/skill-catalog.md](docs/skill-catalog.md).

## Install and quick start

```bash
git clone https://github.com/jmmana/WarSkills.git
cd WarSkills

scripts/install-skill.sh war-naming                         # one skill
scripts/install-skill.sh --all                              # all skills
scripts/install-skill.sh --all --project                    # into ./.claude/skills
scripts/install-skill.sh --all --target /path/to/skills     # other Agent Skills tools
scripts/package-skill.sh skills/war-naming                  # zip for claude.ai (dist/)
```

More options in [docs/installation.md](docs/installation.md).

## Create your own

Scaffold, validate and package a skill with the bundled scripts: see [docs/creating-new-skills.md](docs/creating-new-skills.md). Repository layout: [docs/architecture.md](docs/architecture.md).

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/contributing.md](docs/contributing.md).

## Security

Report vulnerabilities privately through the Security tab ("Report a vulnerability"). See [SECURITY.md](SECURITY.md).

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

## Credits

Created by [Juan Manuel Castillo Pinto](https://github.com/jmmana).

## Related

[Agent-Skill-Template](https://github.com/jmmana/Agent-Skill-Template): a template and guides for building your own Agent Skills.
