# Flaky tests

A flaky test passes and fails on the same code. It erodes trust in the suite, so handle it deliberately.

## Detect

1. Re-run the single test 3 times in a row, same code, same machine.
   ```bash
   for run in 1 2 3; do npx vitest run src/foo.test.ts -t "name" > /dev/null 2>&1 && echo "pass" || echo "fail"; done
   ```
2. Same result 3 times: not flaky. Treat as a real failure (always fail) or a pass.
3. The result varies: flaky.
4. Also try the test alone and inside its file: a test that fails only in a group depends on shared state or order.

## Common causes

| Cause | Sign | Direction of the fix |
|---|---|---|
| Time, dates, timezones | Fails near midnight or on other machines | Inject a clock, use fake timers |
| Randomness | Different failures each run | Seed the generator or inject it |
| Shared state or order | Fails only with other tests | Reset state in setup and teardown; isolate |
| Async not awaited | Passes when the machine is fast | Await the real signal, not a sleep |
| External service or network | Fails when offline or slow | Stub the boundary |
| Parallelism, ports, files | Fails only in CI | Unique ports and temp folders per test |

## Quarantine, never delete

1. Open an issue with the test name, the failure output, how many of 3 runs failed and the suspected cause.
2. Mark the test with the runner's skip or quarantine feature and put the issue link in the reason (for example `it.skip`, `@pytest.mark.skip(reason=...)`, `[Fact(Skip = "...")]`, `skip:` in Dart).
3. Keep the test file; the test is evidence of a real requirement.
4. Fix the cause, then un-quarantine in the same change that fixes it.

## Report

```
Flaky: <test name>, 1 of 3 runs failed
Cause: <suspected>
Action: quarantined with issue <link>, not deleted
```
