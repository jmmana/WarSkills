# war-release

An Agent Skill for Claude Code that ships every improvement as a proper release: one version across all manifests, a CHANGELOG entry, a `vX.Y.Z` tag, publishing from CI, README and docs updated in the same pass, and a post-publish install check.

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-release
```

## Usage

Ask: "Release the fix we just merged." Or run the bump script directly:

```bash
skills/war-release/scripts/bump-version.sh patch --dry-run
skills/war-release/scripts/bump-version.sh patch
```

It handles `package.json`, `pyproject.toml`, `*.csproj` and `pubspec.yaml`, fails when they disagree, and prints a CHANGELOG skeleton.

## Files

| Path | Purpose |
|---|---|
| `SKILL.md` | Rules, workflow, checklist |
| `scripts/bump-version.sh` | Multi-manifest version bump |
| `references/semver.md` | Choosing the bump |
| `references/registries.md` | Publishing commands and official docs |
| `examples/patch-release.md` | Worked example |
