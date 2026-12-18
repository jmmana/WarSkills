# Example: splitting `utils.ts`

## Situation

`src/utils.ts` has 420 lines and mixes date formatting, config parsing and string helpers. Many files import from it.

## Step 1: find and size it

```
$ scripts/find-large-files.sh src/
src/utils.ts:1: file-too-long: 420 lines (max 300), 14 top-level definitions
```

(Output is illustrative.)

## Step 2: plan

| New file | Moves from `utils.ts` |
|---|---|
| `format-date.ts` | `formatDate`, `formatRelativeTime` and their private helper |
| `parse-config.ts` | `parseConfig`, `ConfigOptions` type |
| `slugify.ts` | `slugify`, `normalizeWhitespace` |

`utils.ts` stays and re-exports everything, so no caller changes.

## Step 3: move one piece (first commit)

1. Create `format-date.ts` with the cut code, plus its imports.
2. In `utils.ts`, replace the cut code with `export { formatDate, formatRelativeTime } from './format-date';`.
3. Move `format-date.test.ts` cases into their own test file.
4. Run the type-check and `npx vitest run src/format-date.test.ts` (only the affected tests).
5. Commit: `refactor(utils): move date formatting to format-date.ts`.

## Step 4: repeat

Same steps for `parse-config.ts`, then `slugify.ts`, one commit each.

## Step 5: finish

`utils.ts` is now about ten lines of re-exports. A separate, optional commit updates internal imports to the new files. External callers keep importing `utils`.

## What did not happen

No logic changed, no function was renamed, no import path used by outside callers broke. Renames or cleanups, if wanted, are separate commits afterwards.
