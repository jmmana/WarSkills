---
name: war-size-budget
description: Measures what a web library or app costs users on first load (minified ESM bundle, gzip -9) and enforces a size budget against a reference library or the last release, in CI. Use when adding dependencies or features to front-end code, comparing bundle size with a competitor, setting a performance budget, or when a size check fails.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Size Budget

Measure what users download on first load, compare it with a reference, and fail CI when it grows past the budget.

## Rules

1. Measure first load only: what the page downloads before the user interacts. Track lazy features separately; they never count against the first-load budget.
2. Budget = reference x (1 + margin). Default margin is 5 %. The reference is the competitor's equivalent component or your own last release.
3. Use the same bundler and the same flags on both sides, or the comparison means nothing.
4. State whether CSS is included. Default: CSS ignored, JavaScript only.
5. Keep budgets in a committed `budgets.json` and gate them in CI. Raising a budget is a reviewed change with a reason.
6. Compare like with like: same feature set, same minifier, same gzip level (`gzip -9`).
7. When over budget, find what grew, then move optional code behind a dynamic `import()`. Do not just raise the budget.

## Measure

```bash
# Bundle an entry file with esbuild (needs Node), then gzip -9
bash scripts/measure-size.sh --entry src/index.ts

# Measure an already-built file (no network, no Node)
bash scripts/measure-size.sh --file dist/index.js

# Check against a budget, or a reference plus margin
bash scripts/measure-size.sh --file dist/index.js --budget 15000
bash scripts/measure-size.sh --entry src/index.ts --reference 14200 --margin 5 --json
```

`--entry` runs `npx --yes esbuild FILE --bundle --minify --format=esm`. Exit codes: 0 within budget, 1 over budget, 64 usage error.

## Workflow

1. **Pick the reference.** Build the competitor's or last release's equivalent with the same command and record its gzip bytes.
2. **Measure yours** with the same flags.
3. **Compute the budget** (`--reference` and `--margin`) and write it to `budgets.json`.
4. **Gate in CI.** See [ci-gate.md](references/ci-gate.md).
5. **If it fails**, produce a metafile (`esbuild --metafile=meta.json`) or use `--analyze`, find the largest inputs, and apply [reducing-size.md](references/reducing-size.md).
6. **Re-measure** and record the result in the PR.

## Checklist

- [ ] Same bundler, flags and gzip level on both sides
- [ ] First load measured; lazy chunks listed separately
- [ ] CSS inclusion stated
- [ ] `budgets.json` updated and committed
- [ ] CI step fails on exit code 1
- [ ] Over-budget fixes use dynamic `import()`, not a bigger budget

## Common mistakes

- Comparing a minified bundle with an unminified one, or gzip levels that differ.
- Counting lazy chunks in the first-load number, or hiding first-load code in a lazy chunk to pass.
- Raising `budgets.json` to make CI green instead of finding what grew.
- Measuring a pre-built dist on one side and a fresh bundle on the other.
- Not saying whether CSS is included.

## What to put in the PR

The command, the reference (package and version or release tag), the bytes before and after, the budget, and the list of lazy chunks.

## Go deeper

- [references/methodology.md](references/methodology.md): what to measure and how to keep it fair
- [references/reducing-size.md](references/reducing-size.md): finding and cutting weight
- [references/ci-gate.md](references/ci-gate.md): `budgets.json` and a workflow step
- [examples/over-budget.md](examples/over-budget.md): a failing check, fixed
- esbuild docs: https://esbuild.github.io/
