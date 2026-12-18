# Methodology

## What counts

First load is what the page downloads before the user interacts: the entry module and every static import. Lazy chunks loaded after interaction are tracked separately and never counted here.

## Fair comparison

- Same bundler, same flags: `esbuild FILE --bundle --minify --format=esm`.
- Same compression: `gzip -9 -c | wc -c`.
- Same scope: the equivalent component or feature on both sides, with the same optional features enabled.
- Bundle each side from its public entry point, as a user would import it.
- State whether CSS is included. A simple default is to ignore CSS and say so.
- Peer dependencies the user must install anyway count on neither side, or on both.

## Reference and margin

Budget = reference x (1 + margin). The default margin is 5 %. Pick the reference once per release cycle and write down its source (package and version, or release tag).

## Reporting

Report bytes, not kilobytes only: `14920 B gzip -9 (budget 15310 B)`. Record the command, tool versions and what was excluded, so another person can reproduce the number.

## Pitfalls

- Comparing a minified bundle with an unminified one.
- Measuring a pre-built dist from one side and a fresh bundle from the other.
- Forgetting that tree shaking depends on side-effect-free imports.
