# Example: a failing size check

The reference is the last release at 14200 bytes, so the budget at 5 % is 14910.

```
$ bash scripts/measure-size.sh --entry src/index.ts --reference 14200 --margin 5
src/index.ts: gzip -9: 15870 bytes
src/index.ts:1: over-budget: 15870 bytes > budget 14910 bytes
```

Exit code 1 fails CI.

## Fix

1. Build a metafile and sort inputs by size. A date-formatting module imported by the core is the biggest new input.
2. The core uses it only when a `format` option is set. Move it behind `await import('./format.js')`.
3. Re-measure:

```
src/index.ts: gzip -9: 14610 bytes
src/index.ts: within budget (14910 bytes)
```

4. Keep the lazy chunk listed separately in the PR. The budget was not raised.
