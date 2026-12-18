---
name: war-reuse-first
description: Stops duplicate code: before writing a new function it searches the function catalog and the codebase for one that already does the job, then reuses it, extends it without breaking callers, or creates a shared one and documents it (what it does, who uses it, its size) in a generated catalog. Use before adding a helper, utility or function, when reviewing a pull request for duplicates, or when building or updating a function catalog.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Reuse First

Every function is written once. Before creating one, look for one that already does the job; reuse it, extend it, or create it in a shared place and document it so the next person finds it.

## Workflow

1. **Name the need as verb + object.** "Format a date for display" becomes `format date`. If you cannot name it in two words, the function is probably doing two jobs.
2. **Search the catalog and the code.**
   ```bash
   scripts/find-similar.sh "format date" src/        # top 10 by default
   scripts/find-similar.sh "validate tax id" src/ --top 5
   ```
   Output is `file:line name score` (0-100). Also read `CATALOG.md` if the project has one, and grep for the obvious synonyms (`format`, `render`, `to string`). Exit 1 means nothing similar was found.
3. **Decide** with [references/decision-guide.md](references/decision-guide.md):
   - **Reuse as is** when the signature and behaviour fit. Import it; do not copy it.
   - **Extend backwards-compatibly** when it almost fits: add an optional parameter or an options object whose default keeps the old behaviour. Existing callers must not change.
   - **Create a new shared function** only when nothing fits. Put it in the shared folder (for example `functions/<area>/` or `shared/`), never inside one module when a second module will need it.
4. **Document it.** One-line doc comment on the function, then regenerate the catalog:
   ```bash
   scripts/build-catalog.sh src/ --out CATALOG.md
   ```
   The catalog lists name, location, what it does and a used-by count. Format notes: [references/catalog-format.md](references/catalog-format.md).
5. **Reviews reject duplicates.** In a pull request, run `find-similar.sh` on each new function name. A score of 100 or two functions with the same job means: remove one and point callers at the other.

## Rules

- Never copy a function between modules. Share it.
- Never change the behaviour of an existing function for a new caller without checking every current caller (the used-by count and a grep tell you who they are).
- A public function's name and signature stay stable; extend with optional parameters, and deprecate instead of renaming.
- A function with a used-by count of 0 in the catalog is a candidate for removal, but check public exports and dynamic use before deleting.
- Keep the one-line doc comment honest: it is what the catalog and `find-similar.sh` search.

## Checklist

- [ ] The need is named as verb + object
- [ ] `find-similar.sh` run, results read (not only the top hit)
- [ ] Decision recorded: reuse, extend or create
- [ ] If extended: existing callers unchanged and tests pass
- [ ] If created: in the shared folder, one-line doc comment, catalog regenerated
- [ ] No function copied between modules

## Limits

Both scripts use simple per-language regexes, not a parser. TypeScript/JavaScript and Python are reliable; C# and Dart are best effort. The search matches names and doc-comment words, not behaviour: also search by what the code does, not only by what you would call it. Class methods in TS/JS are not listed.

## Cost tip

The search and the catalog build are mechanical: a Haiku subagent can run them and return only the top matches (see the `war-token-optimizer` skill).

## Go deeper

- [references/decision-guide.md](references/decision-guide.md): reuse vs extend vs create, and how to extend safely.
- [references/catalog-format.md](references/catalog-format.md): the generated catalog and how to keep it fresh.
- Example: [examples/duplicate-caught.md](examples/duplicate-caught.md).
