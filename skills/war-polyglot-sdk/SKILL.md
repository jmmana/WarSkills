---
name: war-polyglot-sdk
description: Keeps one library consistent across Python, TypeScript/Node, .NET and Dart: the same API in each language's naming convention, shared JSON test vectors that every binding must pass, one version released together and parallel docs. Use when adding a feature to a multi-language SDK, porting a function to another language, reviewing a binding for drift, or setting up shared test vectors.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Polyglot SDK

Keep Python, TypeScript/Node, .NET and Dart bindings of one library behaving the same, while each reads like native code.

## Rules

1. One spec is the source of truth for every binding: function list, inputs, outputs, error codes. Bindings follow the spec; the spec never follows one binding.
2. A feature is done only when every binding passes the same shared test vectors.
3. Names map 1:1 through the convention table, so a reader can find any function in any language.
4. Errors map to equivalent exception types with the same error codes in every language.
5. All bindings release together under one version number.
6. Docs show the same example in every language.
7. Public names never change silently: renaming is a breaking change in all bindings at once.

## Naming

| Thing | Python | TypeScript | C# | Dart |
|---|---|---|---|---|
| Function | `snake_case` | `camelCase` | `PascalCase` | `lowerCamelCase` |
| Type / class | `PascalCase` | `PascalCase` | `PascalCase` | `PascalCase` |
| Constant | `UPPER_SNAKE` | `UPPER_SNAKE` | `PascalCase` | `lowerCamelCase` |

Get the exact forms with `bash scripts/name-map.sh validate_tax_id` (add `--json` for machines). Details and file or package names: [naming-map.md](references/naming-map.md).

## Workflow: add a function

1. **Spec first.** Write the function's name, inputs, output and error codes in the spec.
2. **Vectors next.** Add cases to the shared vectors file, then run `bash scripts/check-vectors.sh vectors.json`. It checks names are unique and each case has an input and exactly one of `expected` or `error`.
3. **Map names** with `scripts/name-map.sh`.
4. **Implement in the reference binding**, run the vectors.
5. **Port to each other binding**, each loading the same vectors file (see [test-vectors.md](references/test-vectors.md)).
6. **Docs.** Add the same example in every language.
7. **Release together** ([release-together.md](references/release-together.md)).

## Reviewing a binding for drift

- Every spec function exists, with the mapped name and the same argument order.
- Same defaults, same edge-case behavior (empty input, null, Unicode, rounding).
- Same error codes; exception type follows the language's idiom.
- The binding runs the shared vectors in CI; no binding-only cases hide a divergence.
- Version and changelog entry match the others.

## Checklist

- [ ] Spec updated
- [ ] Vectors added and validated
- [ ] All four bindings pass the same vectors
- [ ] Names match the convention table
- [ ] Error codes identical across bindings
- [ ] Docs example in every language
- [ ] One version across packages

## Common mistakes

- Adding behavior in one binding first and "porting later" without vectors, so the bindings drift.
- Copying the vectors file into each language folder; keep one copy.
- Different default values or rounding per language.
- Matching error messages instead of error codes.
- Releasing one binding alone with a bumped version.
- Docs examples that differ between languages.

## Go deeper

- [references/naming-map.md](references/naming-map.md)
- [references/test-vectors.md](references/test-vectors.md)
- [references/release-together.md](references/release-together.md)
- [examples/add-a-function.md](examples/add-a-function.md): `validate_tax_id` in four languages
