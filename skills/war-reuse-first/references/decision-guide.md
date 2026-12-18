# Decision guide: reuse, extend or create

## Quick table

| Situation | Decision |
|---|---|
| Same job, same inputs and outputs | Reuse as is |
| Same job, one extra option or input | Extend backwards-compatibly |
| Same job, different return type or error behaviour | Create a thin new function that calls the existing one |
| Similar name, different job | Create new; pick a name that tells them apart |
| Two functions in the repo already do the same job | Merge them: keep one, point callers at it, deprecate the other |
| Nothing close | Create in the shared folder and document it |

## How to extend without breaking callers

1. List the callers (grep the name; read the used-by count in the catalog).
2. Add the new behaviour behind a new optional parameter, or an options object, with a default that reproduces today's behaviour.
3. Keep the old positional parameters in the same order. Never reorder or remove them.
4. Do not change the return type or the thrown errors for existing inputs.
5. Add a test for the old behaviour (if missing) before touching the code, then a test for the new option.
6. If the change cannot be backwards-compatible, add a new function with a new name and deprecate the old one; remove it only in a major version.

Language notes:

- TS/JS: add an optional `options` object last; give it defaults with destructuring.
- Python: add a keyword-only parameter with a default (after `*`).
- C#: add an overload or an optional parameter; remember optional parameters are compiled into callers, so a library consumer must recompile. An overload is safer for public APIs.
- Dart: add an optional named parameter with a default.

## Where shared code lives

Pick one shared location per project and say it in the project docs, for example `functions/<area>/<name>.ts` or `shared/`. A function that two modules need belongs there, not in one of the modules. The function stays one per file when the language allows (see the `war-naming` skill).

## When duplication is acceptable

- The two pieces look alike today but change for different reasons (for example validation rules of two separate products). Wait for a third use before sharing.
- A tiny expression (one line, no logic) is clearer inline than behind a function.
- Generated code and test fixtures.

Say so in the review when you choose this, so it reads as a decision and not an oversight.
