---
name: war-test-triage
description: Runs only the tests affected by a change and turns long test output into a short failure summary with the likely cause and the smallest fix, for Vitest, Jest, pytest, dotnet test and flutter test. Use after editing code, when tests fail, when CI is red, when test output is too long to read, or when a test looks flaky.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Test Triage

Run the tests that matter, read a summary instead of a log, and fix the smallest thing that makes the test honest again.

## Rules

1. **Run the affected tests first.** Run the full suite only before a pull request or in CI.
2. **Keep the summary to at most 15 lines**: failing tests, the first error of each, the suspected cause, the next step.
3. **Check flakiness by re-running the single test 3 times.** If the result varies, it is flaky: quarantine it with an issue and never delete it. Details in [references/flaky-tests.md](references/flaky-tests.md).
4. **Never make a test pass by weakening its assertion without saying so.** If the assertion was wrong, say why in the commit message and the summary.
5. **Never paste a whole log into the conversation.** Summarize it with the script first.

## Workflow

1. **Find the affected tests.**
   ```bash
   scripts/affected-tests.sh                 # changed files vs HEAD, plus untracked
   scripts/affected-tests.sh --base main     # changed files vs main
   scripts/affected-tests.sh src/foo.ts      # explicit files
   ```
   It prints existing test paths by naming convention (`foo.test.ts`, `foo.spec.ts`, `__tests__/foo.ts`, `test_foo.py`, `foo_test.py`, `FooTests.cs`, `FooTest.cs`, `foo_test.dart`). A source with no test is reported as `file:1: no-test: ...`; decide whether the change needs a new test.
2. **Run them** with the single-file command of your runner ([references/runners.md](references/runners.md)). Send the output to a file, not to the screen:
   ```bash
   npx vitest run src/foo.test.ts > /tmp/test.log 2>&1 || true
   ```
3. **Summarize.**
   ```bash
   scripts/summarize-log.sh /tmp/test.log          # at most 15 lines
   some-test-command 2>&1 | scripts/summarize-log.sh - --max 10
   ```
   Output lines are `FAIL <test>`, `ERROR <message>` and `file:line: failure-location`. Exit 1 means failures were found, 0 means none.
4. **Diagnose** from the summary and the failing test's source, not from the whole log. Open only the files named by the locations. State the suspected cause in one sentence: code bug, wrong test, changed contract, environment, or flaky.
5. **Fix the smallest thing**: the code if the test is right, the test if the contract really changed (say so), the environment if the failure is not about the code. Re-run only that test, then the affected set.
6. **Report in at most 15 lines**:
   ```
   Failing: <test names>
   First error: <one line each>
   Cause: <one sentence>
   Fix: <what changed, or the next step>
   Status: <re-run result>
   ```
7. **Before the pull request**, run the full suite once. On red CI, get the log of the failing job, summarize it with the same script, and follow the same loop (see [examples/red-ci.md](examples/red-ci.md)).

## Checklist

- [ ] Only affected tests ran during the loop
- [ ] Output went to a file and was summarized, not pasted
- [ ] Each failure has a one-line cause
- [ ] No assertion weakened silently
- [ ] Flaky tests re-run 3 times, quarantined with an issue, not deleted
- [ ] Full suite run once before the pull request

## Limits

`summarize-log.sh` matches common patterns of the five runners with regexes. A custom reporter or a new runner version may need a look at the raw log: read the tail of the file (`tail -n 40`) rather than all of it. `affected-tests.sh` maps by file name only, so it misses tests that cover code indirectly; use the runner's own related-tests feature when you need that.

## Cost tip

Running tests and summarizing logs is mechanical: delegate it to a Haiku subagent that returns the 15-line report (see the `war-token-optimizer` skill).

## Go deeper

- [references/runners.md](references/runners.md): single-file and single-test commands per runner.
- [references/flaky-tests.md](references/flaky-tests.md): detect, quarantine, fix.
- Example: [examples/red-ci.md](examples/red-ci.md).
