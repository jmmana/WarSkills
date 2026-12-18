# Catalog format

`scripts/build-catalog.sh` writes a Markdown table:

```markdown
| Function | Location | What it does | Used by |
|---|---|---|---|
| `formatDate` | `src/lib/format-date.ts:2` | Formats a date as ISO text. | 2 |
```

| Column | Source |
|---|---|
| Function | The declared name |
| Location | File and line of the definition |
| What it does | The one-line doc comment (JSDoc first line, docstring first line, C# `<summary>`, Dart `///`); `(no doc comment)` if missing |
| Used by | Number of other files that contain the name as a whole word (all files that contain it, minus the defining file) |

## What the count means

It is a fast signal, not a call graph: a file that only mentions the name in a comment or string counts, and a test file counts. A count of 0 suggests unused code; a high count means a change needs care.

## What is skipped

Test files (`*.test.*`, `*.spec.*`, `test_*.py`, `*_test.py`, `*_test.dart`, `*Tests.cs`), generated files (`*.g.cs`, `*.g.dart`, `*.freezed.dart`, `*.min.js`, `*.d.ts`) and the folders node_modules, dist, build, vendor, bin, obj and .git.

## Keeping it fresh

- Regenerate the catalog in the same change that adds, renames or removes a function.
- Do not edit the generated file by hand; fix the doc comment instead.
- To check it in CI, regenerate and fail if `git diff --exit-code CATALOG.md` reports a change.
- Optional size column: add a manual "Size" note per function when the project has a size budget (for example a bundle-size limit). The script does not measure size.
