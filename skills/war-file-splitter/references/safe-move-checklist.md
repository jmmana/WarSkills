# Safe move checklist

## Before

- [ ] Working tree clean; tests green on the file's area before you start
- [ ] Public exports of the file listed (they must stay reachable)
- [ ] Callers found with a grep of the module path and each exported name
- [ ] Plan written: new files, what moves, what stays
- [ ] Side effects at import time identified (registrations, global state, polyfills); their order must not change
- [ ] Tests for the code located (they move with it)

## During (one piece at a time)

- [ ] Cut and paste only; no edits to the logic, names or formatting inside the piece
- [ ] Imports added to the new file; import added to the original
- [ ] Re-export added in the original (or barrel) under the same name
- [ ] Shared helpers used by several pieces moved first, to their own file
- [ ] Type-check or compile passes
- [ ] Affected tests pass (only those)

## After

- [ ] One commit for the piece, message says what moved and where
- [ ] Public API unchanged: same import paths, same names, same signatures
- [ ] No new circular imports
- [ ] No leftover unused imports in the original
- [ ] Moved tests still discover and run (watch test-runner globs and path-based mocks)
- [ ] When all pieces are done: optional separate commit to update internal imports to the new files

## Red flags

| Sign | Meaning | Action |
|---|---|---|
| Move needs a logic edit | Piece is coupled to something else | Extract the coupling first |
| New circular import | Shared type or constant lives in the wrong file | Move it to its own file |
| Tests fail only after moving | Path-based mocks or module-level state | Fix paths; if state, keep the order |
| Original file still large | Pieces too coarse | Split the remainder by purpose |
