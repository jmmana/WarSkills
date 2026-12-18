---
name: war-file-splitter
description: Splits large source files by purpose into small single-responsibility files without breaking the public API: finds oversized files, plans the split, moves one piece at a time, keeps re-exports, updates imports and runs only the affected tests. Use when a file is too long, mixes several responsibilities, is hard to review, or when the user asks to split, break up or modularize code.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War File Splitter

Turn one large file into several small ones, each with one responsibility, while every caller keeps working. The split is a pure move: no behaviour changes.

## Rules

1. **Split by purpose, not by line count alone.** One responsibility per file. A 400-line file with one cohesive job may stay; a 150-line file that mixes parsing, formatting and I/O should split.
2. **The public entry point stays stable.** Re-export from the original module or barrel so existing imports keep working.
3. **Move first, improve later.** Never change logic while moving. Rename, clean up and optimise in separate commits.
4. **One moved piece per commit.** Tests travel with their code.
5. **After each move, run the type-check and the affected tests**, not the whole suite.

## Workflow

1. **Find candidates.**
   ```bash
   scripts/find-large-files.sh                      # files over 300 lines, largest first
   scripts/find-large-files.sh --max-lines 200 --top 10 src/
   ```
   Output: `file:1: file-too-long: N lines (max L), D top-level definitions`. Many definitions in a long file is the strongest signal. Exit 1 means at least one file is over the limit.
2. **Plan before moving.** Read the file once (or ask a Haiku subagent for an outline). Group its definitions by purpose and write the plan: new file names, what moves where, what stays. Name files with the `war-naming` standard (one function per file where the language allows).
3. **Check who depends on it.** Grep the imports of the file. Public exports must stay reachable under the same path and name.
4. **Move one piece.** Cut a group into its new file, add the import in the original, add a re-export so outside callers see no change. Use the pattern for your language in [references/split-patterns.md](references/split-patterns.md).
5. **Verify.** Type-check or compile, then run only the tests that cover the moved code (see the `war-test-triage` skill). Fix import paths, nothing else.
6. **Commit** the move alone with a message such as `refactor(<area>): move <piece> to <file>`. Repeat from step 4 for the next piece.
7. **Finish.** When the original holds only re-exports and a small core, stop. Optionally update internal imports to point at the new files in a separate commit, leaving the re-exports for external callers.

Use the full list in [references/safe-move-checklist.md](references/safe-move-checklist.md) for risky moves (shared state, circular imports, side effects at import time).

## Checklist

- [ ] Candidates found with `find-large-files.sh` and one chosen
- [ ] Plan written: new files, what moves, what stays
- [ ] Public exports and callers listed
- [ ] Each piece moved alone, with a re-export in the original
- [ ] Type-check and affected tests pass after every move
- [ ] No logic changed, no renames mixed in
- [ ] One commit per moved piece

## Stop conditions

- A moved piece needs a logic change to compile: stop, undo the move, and split differently (for example extract the shared dependency first).
- A circular import appears: move the shared type or constant to its own file, then retry.
- Tests fail for a reason unrelated to paths: revert the move and investigate before continuing.

## Cost tip

Finding candidates, outlining a file and fixing import paths are mechanical: give them to Haiku. A Sonnet agent does the moves. Keep Opus for a final review when the file is part of the public API (see the `war-token-optimizer` skill).

## Go deeper

- [references/split-patterns.md](references/split-patterns.md): TS barrels, Python `__init__` re-exports, C# one type per file and partial classes, Dart `export`.
- [references/safe-move-checklist.md](references/safe-move-checklist.md): before, during and after a move.
- Example: [examples/split-a-utils-file.md](examples/split-a-utils-file.md).
