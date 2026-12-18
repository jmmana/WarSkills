# Skill catalog

| Skill | Category | What it does | Scripts | Docs |
|---|---|---|---|---|
| [war-file-splitter](../skills/war-file-splitter/) | Code quality | Splits large files by purpose into small modules while keeping the public API stable. | `find-large-files.sh` | [README](../skills/war-file-splitter/README.md) |
| [war-naming](../skills/war-naming/) | Code quality | Strict language-aware naming standard for files, functions, variables and booleans, checked on changed code only. | `check-names.sh` | [README](../skills/war-naming/README.md) |
| [war-reuse-first](../skills/war-reuse-first/) | Code quality | Searches for existing functions before writing new ones and generates a function catalog. | `build-catalog.sh`, `find-similar.sh` | [README](../skills/war-reuse-first/README.md) |
| [war-test-triage](../skills/war-test-triage/) | Code quality | Runs only affected tests and summarizes failing output into a short cause and fix. | `affected-tests.sh`, `summarize-log.sh` | [README](../skills/war-test-triage/README.md) |
| [war-public-ready](../skills/war-public-ready/) | Shipping | Scans a repo for secrets, personal data, home paths and missing files before going public. | `scan-public.sh` | [README](../skills/war-public-ready/README.md) |
| [war-readme](../skills/war-readme/) | Shipping | Writes and audits clean READMEs with an English/Spanish pair kept in sync. | `check-readme.sh` | [README](../skills/war-readme/README.md) |
| [war-release](../skills/war-release/) | Shipping | Bumps versions across manifests, writes changelog, tags and publishes from CI. | `bump-version.sh` | [README](../skills/war-release/README.md) |
| [war-mcp-server](../skills/war-mcp-server/) | Architecture & performance | Builds and reviews safe MCP servers: strict schemas, limits, Inspector tests, registry publishing. | `check-tool-names.sh` | [README](../skills/war-mcp-server/README.md) |
| [war-polyglot-sdk](../skills/war-polyglot-sdk/) | Architecture & performance | Keeps one SDK consistent across Python, TypeScript, .NET and Dart with shared test vectors. | `check-vectors.sh`, `name-map.sh` | [README](../skills/war-polyglot-sdk/README.md) |
| [war-size-budget](../skills/war-size-budget/) | Architecture & performance | Measures first-load gzip size and enforces a size budget in CI. | `measure-size.sh` | [README](../skills/war-size-budget/README.md) |
| [war-token-optimizer](../skills/war-token-optimizer/) | Cost & context | Routes each task to the cheapest model that does it well (Fable only with explicit approval), delegates bulk reads to subagents, keeps the main context clean. | `classify-task.sh` | [README](../skills/war-token-optimizer/README.md) |

## How skills are added

Every skill lives in `skills/war-<name>/` and its folder name equals the `name` in `SKILL.md`. Names are lowercase letters, digits and hyphens, and never contain `claude` or `anthropic`. Create one with `scripts/create-skill.sh`, check it with `scripts/validate-skill.sh`, add a smoke test, and add a row to this table in the same pull request. See [creating-new-skills.md](creating-new-skills.md) and [contributing.md](contributing.md).
