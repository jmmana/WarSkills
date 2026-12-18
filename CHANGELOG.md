# Changelog

All notable changes are documented here. Format based on [Keep a Changelog](https://keepachangelog.com/), versioning follows [SemVer](https://semver.org/).

## [0.2.0] - 2026-12-18

### Added
- Ten skills: `war-naming`, `war-file-splitter`, `war-reuse-first`, `war-test-triage`, `war-public-ready`, `war-readme`, `war-release`, `war-mcp-server`, `war-polyglot-sdk`, `war-size-budget`.
- `scripts/test-skills.sh` and one smoke test per skill under `tests/skills/`.
- `docs/architecture.md` (repository layout and contribution pipeline).
- CI steps for smoke tests, the public-readiness scan and the README check.

### Changed
- The README is now a clean catalog of skills; usage examples and diagrams moved to the skill READMEs and `docs/architecture.md`.
- `docs/skill-catalog.md` lists all 11 skills with scripts and docs.

## [0.1.0] - 2026-12-18

### Added
- `war-token-optimizer` skill: routes each task to the cheapest model that does it well (Haiku, Sonnet, Opus; Fable only with explicit approval).
- Scripts to create, validate, install and package skills.
- Skill templates (basic, advanced, plugin).
- GitHub Actions validation workflow.
- Documentation: installation, creating skills, contributing, model routing, skill catalog.
- English README with a Spanish translation (`README.es.md`).
