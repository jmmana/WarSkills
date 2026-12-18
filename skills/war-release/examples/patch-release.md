# Example: patch release

Situation: a bug fix was merged; the repo has `package.json` and `pyproject.toml` at 1.4.2.

```bash
git log v1.4.2..HEAD --oneline          # confirm only fixes landed
skills/war-release/scripts/bump-version.sh patch --dry-run
```

```text
./package.json: 1.4.2 -> 1.4.3
./pyproject.toml: 1.4.2 -> 1.4.3
```

Then:

1. Run the script without `--dry-run`.
2. Paste the printed skeleton at the top of CHANGELOG.md, fill `### Fixed` with the real fix, keep the date.
3. Update README or docs if the fix changes documented behavior.
4. Open `chore(release): v1.4.3`, merge when CI is green.
5. Push tag `v1.4.3`; CI publishes with provenance or trusted publishing.
6. `gh release create v1.4.3 --generate-notes`.
7. In a temp directory, install `1.4.3` from the registry and confirm the version.
