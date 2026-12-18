# Reducing size

## Find what grew

1. Produce a metafile: `npx esbuild src/index.ts --bundle --minify --format=esm --metafile=meta.json --outfile=out.js`.
2. Inspect it with `--analyze` or the esbuild bundle analyzer (see https://esbuild.github.io/analyze/).
3. Sort inputs by bytes. Compare with the metafile of the last release to see the delta.

## Cut it

- Move optional features behind a dynamic `import()` loaded only when used; keep the core to what every page needs.
- Replace large dependencies with a small function when you use one helper from them.
- Import named members from ESM builds, not whole namespaces or CommonJS entry points.
- Mark side-effect-free packages (`"sideEffects": false`) so unused code can be dropped.
- Remove duplicate copies of the same helper across modules: share one.
- Drop dead feature flags and legacy fallbacks.
- Do not ship source maps or debug code in the measured entry.

## Verify

Re-run `measure-size.sh` with the same flags and record before and after in the PR. Check that the lazy chunk still loads when the feature is used.
