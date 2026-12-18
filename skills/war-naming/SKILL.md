---
name: war-naming
description: Applies a strict, language-aware naming standard to files, functions, variables, booleans and constants in TypeScript/JavaScript, Python, C# and Dart, and checks only new or changed code so legacy code never blocks work. Use when creating or renaming files, functions or variables, reviewing a diff for naming, setting up a naming convention, or when the user asks how to name something.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Naming

One naming standard for files, functions, variables, booleans and constants. Names are read far more often than written, so they must say what a thing is or does without a comment.

## Rules

1. **One exported function per file**, file named after it, where the language allows it. TS/JS `format-date.ts` exports `formatDate`; Python `format_date.py`; Dart `format_date.dart`. C#: one public type per file, named after the type (`DateFormatter.cs`).
2. **Function = approved verb + object**: `parseConfig`, `validate_tax_id`, `BuildReport`. Verbs are in [references/approved-verbs.md](references/approved-verbs.md). Avoid vague verbs (`do`, `process`, `manage`, and `handle` without an object).
3. **Full words.** Allowed abbreviations: id, url, uri, api, db, io, ui, html, css, json, xml, http, sql, jwt, uuid. Banned: btn, cfg, tmp, val, obj, arr, str, idx, cnt, msg, err (in names), usr, pwd.
4. **Booleans read as yes/no questions**: `is`, `has`, `can`, `should` (Python `is_ready`, C# `IsReady`).
5. **Constants** follow the language: TS/JS and Python `UPPER_SNAKE`; C# PascalCase; Dart lowerCamelCase (`const maxRetries`).
6. **Private members**: TS/JS `#field`; Python `_name`; C# `_camelCase` fields; Dart `_name`.
7. **Feature files are named after the option that turns them on**: the `loading` option lives in `loading.ts`.
8. **Every function gets a one-line doc comment**: JSDoc `/** ... */`, a docstring, C# `/// <summary>`, Dart `///`.
9. **Public API names never change.** Add the new name, deprecate the old one, remove it only in a major version.
10. **Check new and changed code only.** Never rename legacy code just to satisfy the checker.

Each rule has a one-line reason in [references/rules.md](references/rules.md); per-language details are in [references/languages.md](references/languages.md).

## Workflow

1. **Before naming**, say what the thing is or does in a plain sentence, then pick verb + object from the sentence.
2. **Create or rename** following the rules. Check the neighbours first: if the project already has a stricter convention, follow it and say so.
3. **Check the diff**:
   ```bash
   scripts/check-names.sh                 # changed files vs HEAD
   scripts/check-names.sh --base main     # changed files vs main
   scripts/check-names.sh --strict src/   # explicit paths, verb warnings become errors
   ```
   Output is `file:line: rule: message`. Exit 0 means no errors (warnings allowed), 1 means errors, 64 means bad usage.
4. **Fix errors**, review warnings. A warning is a prompt to think, not an order (for example a verb that is not on the list but is clearly right: add it to the table).
5. **Renaming a public name?** Do not rename. Add the new name, keep the old one as a deprecated alias, and remove it only in a major version.
6. **Renaming many things?** Rename in one commit with no logic changes, and hand mechanical renames to a Haiku subagent (see the `war-token-optimizer` skill).

## Checklist

- [ ] File name matches its single exported function or type
- [ ] Every function starts with an approved verb and has an object
- [ ] No banned abbreviation in a declared name
- [ ] Booleans start with is/has/can/should
- [ ] Constants and private members follow the language
- [ ] One-line doc comment on every new function
- [ ] No public name changed without deprecation
- [ ] `check-names.sh` shows no errors

## Limits

`check-names.sh` uses simple per-language regexes, not a parser. It reads declarations on one line, skips class methods in TS/JS, and can miss or over-flag unusual syntax. Treat it as a fast first pass and read the diff yourself.

## Go deeper

- [references/rules.md](references/rules.md): every rule with its reason.
- [references/languages.md](references/languages.md): the table per language.
- [references/approved-verbs.md](references/approved-verbs.md): verbs, meanings and verbs to avoid.
- Example: [examples/review-a-diff.md](examples/review-a-diff.md).
