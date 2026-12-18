---
name: war-release
description: Ships every improvement as a proper release: bumps the semantic version in package.json, pyproject.toml, .csproj or pubspec.yaml, writes the CHANGELOG entry, tags, publishes to npm, PyPI, NuGet or the MCP Registry from CI, and updates README and docs in the same pass. Use when releasing, publishing a package, bumping a version, writing release notes, or after merging a user-facing change.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Release

Every user-facing improvement ships as a versioned release, with docs updated in the same pass. Releasing is never "optional".

## Rules

1. One version across all files and registries. Bump them together with `scripts/bump-version.sh`; it fails when the files disagree.
2. Follow semantic versioning: breaking change = major, new feature = minor, fix = patch. See [references/semver.md](references/semver.md).
3. CHANGELOG ([Keep a Changelog](https://keepachangelog.com/) format), README and docs change in the same PR as the code.
4. Tag `vX.Y.Z` on the merge commit of the release PR.
5. Publish from CI with provenance or trusted publishing, not from a laptop. Commands per registry: [references/registries.md](references/registries.md).
6. After publishing, install from the registry in a clean directory and run the package once to verify.
7. Never put registry tokens in the repo, a commit message or chat. Prefer trusted publishing (no long-lived token).
8. A merged user-facing change that is not released yet is unfinished work. Do not stop at "merged".
9. Run [war-public-ready](../war-public-ready/) before the first public release of a repo.

## Workflow

1. **Decide the bump.** Read the merged changes since the last tag (`git log <last-tag>..HEAD --oneline`). Pick major, minor or patch.
2. **Preview.** `scripts/bump-version.sh minor --dry-run` prints `file: current -> new` per file. Fix any disagreement it reports first.
3. **Bump.** Run it without `--dry-run`. It updates `package.json`, `pyproject.toml`, `*.csproj` and `pubspec.yaml` (a `+build` suffix in pubspec is kept).
4. **Write the CHANGELOG entry** from the skeleton the script prints: Added, Changed, Fixed, with real items, dated today. Add the compare link at the bottom if the file uses them.
5. **Update README and docs** for anything user-visible: install line, usage, version badges, examples.
6. **Open the release PR.** Title `chore(release): vX.Y.Z`. Wait for CI green, merge.
7. **Tag and publish.** Push the tag `vX.Y.Z`; the CI workflow publishes. Create the GitHub release with `gh release create vX.Y.Z --generate-notes`.
8. **Verify.** Install from the registry in a temp directory; check the version printed matches.

## Checklist

- [ ] Version identical in every manifest (script exit 0).
- [ ] CHANGELOG section for the new version, dated.
- [ ] README and docs updated in the same PR.
- [ ] Tag `vX.Y.Z` pushed.
- [ ] Published by CI (provenance or trusted publishing).
- [ ] Installed from the registry and verified.
- [ ] GitHub release created.

## Keep in sync in the same PR

- Version numbers quoted in README, docs, install snippets and badges.
- Examples and screenshots that show output of the changed feature.
- Translations (for example `README.es.md`) when the README changes.
- Registry metadata files that repeat the version (for example `server.json`).

## Script

`scripts/bump-version.sh <major|minor|patch|X.Y.Z> [--dry-run] [path]`. Exit 0 ok, 1 versions disagree or none found, 64 usage error. Run `--help` for details.

## Go deeper

- [references/semver.md](references/semver.md): choosing the bump, pre-releases, 0.x rules.
- [references/registries.md](references/registries.md): npm, PyPI, NuGet, MCP Registry, GitHub releases.
- Worked example: [examples/patch-release.md](examples/patch-release.md).
