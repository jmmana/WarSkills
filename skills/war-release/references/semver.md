# Semantic versioning

Full spec: https://semver.org/

## Choosing the bump

| Change | Bump |
|---|---|
| Incompatible public API or behavior change | major |
| Backward-compatible new feature | minor |
| Backward-compatible bug fix | patch |
| Docs, tests, internal refactor with a user-visible effect on the package | patch |

The public API is whatever users can call or depend on: exported functions, CLI flags, config keys, file formats. Renaming a public name is a major change.

## 0.x

Before 1.0.0 anything may change, but still bump deliberately: use minor for breaking changes and patch for fixes, and say so in the CHANGELOG.

## Pre-releases

Use a suffix such as `1.4.0-rc.1`. The bump script reads the core `X.Y.Z` and writes plain `X.Y.Z`; for a pre-release pass the full version explicitly, only if the manifest format allows it (PyPI uses PEP 440 forms such as `1.4.0rc1`; check the registry docs).

## Build metadata

pubspec.yaml allows `1.2.3+4`. The script keeps the `+build` part when it bumps.

## CHANGELOG

Keep a Changelog format (https://keepachangelog.com/): newest first, one section per version, dated `YYYY-MM-DD`, grouped as Added, Changed, Deprecated, Removed, Fixed, Security.
