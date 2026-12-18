# Contributing

## Workflow

1. Fork the repository and create a branch from `main`.
2. Scaffold with `scripts/create-skill.sh <name>` (see [creating-new-skills.md](creating-new-skills.md)).
3. Run `scripts/validate-all.sh`. For scripts, also run `bash -n` and `shellcheck`.
4. Add a smoke test at `tests/skills/<name>.sh` (one per skill, run from the repo root, exit non-zero on failure); `scripts/test-skills.sh` runs them all.
5. Add the skill to `docs/skill-catalog.md` and the README catalog table.
6. Add an entry to `CHANGELOG.md`.
7. Open a pull request. CI (`validate-skills`) must pass.

## Commit style

Conventional commits: `feat: ...`, `fix: ...`, `docs: ...`, `ci: ...`, `chore: ...`.

## Skill quality checklist

- Folder and `name` are `war-<kebab-name>`; no `claude` or `anthropic` in the name.
- The description says what the skill does and when to use it.
- The body is short; detail lives in `references/` and `examples/`.
- Any claim about savings is labeled "illustrative" unless measured.
- No secrets, personal data or absolute local paths.
- Scripts: bash, `set -euo pipefail`, `--help`, executable bit, pass `shellcheck`.
- Documentation in English (the README also has a Spanish translation).

## License

By contributing you agree your work is licensed under Apache-2.0. Follow the [Code of Conduct](../CODE_OF_CONDUCT.md). Report security issues as described in [SECURITY.md](../SECURITY.md).
