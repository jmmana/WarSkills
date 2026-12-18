# Release together

All bindings ship the same version number at the same time.

1. **Freeze the spec** and vectors for the release.
2. **Run every binding's tests** against the vectors; block the release if any fails.
3. **Bump one version** in all manifests (`pyproject.toml`, `package.json`, `.csproj`, `pubspec.yaml`) in a single commit. A small script that reads one `VERSION` file avoids drift.
4. **Update one changelog** that lists changes per binding when they differ.
5. **Tag once** (`vX.Y.Z`), then publish from CI: PyPI, npm, NuGet, pub.dev.
6. **Verify installs** from each registry in a clean environment and run the example from the docs.

A breaking change in the spec is a major version in every binding, even if one binding is unaffected. If a registry publish fails, fix and re-release all bindings under the next patch version rather than leaving them out of step.
