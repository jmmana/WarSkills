# Runner commands

Run one file or one test, not the suite. Confirm flags against the runner docs for your version.

| Runner | One file | One test | Docs |
|---|---|---|---|
| Vitest | `npx vitest run <path>` | `npx vitest run <path> -t "<name>"` | https://vitest.dev/guide/cli.html |
| Jest | `npx jest <path>` | `npx jest <path> -t "<name>"` | https://jestjs.io/docs/cli |
| pytest | `pytest <path> -q` | `pytest <path>::<test> -q` | https://docs.pytest.org/en/stable/how-to/usage.html |
| dotnet test | `dotnet test --filter "FullyQualifiedName~<Class>"` | `dotnet test --filter "FullyQualifiedName~<Class>.<Method>"` | https://learn.microsoft.com/dotnet/core/testing/selective-unit-tests |
| flutter test | `flutter test <path>` | `flutter test <path> --plain-name "<name>"` | https://docs.flutter.dev/testing/overview |

## Habits

- Redirect output to a file and summarize it: `<command> > /tmp/test.log 2>&1 || true`, then `scripts/summarize-log.sh /tmp/test.log`.
- Use `run` mode for Vitest (`vitest run`); plain `vitest` starts watch mode and never exits in automation.
- For pytest, `-q` shortens output and `-x` stops at the first failure; `--lf` re-runs only the tests that failed last time.
- For Jest, `--onlyFailures` re-runs failures in watch mode; `--findRelatedTests <source files>` finds tests that import changed files.
- For dotnet, add `--no-build` when you just built, to save time.
- Add `--reporter=dot` (Vitest) or `--silent` (Jest) when the log is huge and only failures matter.

## What to capture when something fails

Failing test name, first error line, expected and actual values, and the file:line of the first frame inside your own code. That is what `summarize-log.sh` extracts.
