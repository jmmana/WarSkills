# Example: a red CI run

## Situation

The pull request check fails. The raw job log is about 4,000 lines.

## Step 1: get the log into a file, not the conversation

```bash
gh run view <run-id> --log-failed > /tmp/ci.log
```

(Check the `gh` documentation for the options of your version.)

## Step 2: summarize

```
$ scripts/summarize-log.sh /tmp/ci.log
FAIL src/billing/total.test.ts > adds tax to the subtotal
FAIL tests/test_report.py::test_empty_report
ERROR AssertionError: expected 108 to be 110
ERROR E       KeyError: 'rows'
src/billing/total.test.ts:31: failure-location
src/billing/total.ts:18: failure-location
tests/test_report.py:12: failure-location
```

(Output is illustrative.)

## Step 3: find what changed

```bash
scripts/affected-tests.sh --base origin/main
```

Both failing tests are in the affected set, so the change is the likely cause, not a flaky environment.

## Step 4: diagnose, reading only the named lines

- `total.ts:18` rounds before adding tax; the test expects rounding after. The code changed in this pull request: code bug.
- `test_empty_report` fails with `KeyError: 'rows'`: the new code no longer returns `rows` for an empty report. The contract changed without a test update: decide with the author, then fix the code (keep `rows` as an empty list).

## Step 5: fix and re-run only those tests

```bash
npx vitest run src/billing/total.test.ts
pytest tests/test_report.py::test_empty_report -q
```

## Step 6: report in at most 15 lines

```
Failing: total.test.ts (adds tax), test_report.py::test_empty_report
First error: expected 108 to be 110; KeyError 'rows'
Cause: rounding moved before tax; empty report lost its rows key
Fix: round after tax; return rows=[] for empty reports (assertions unchanged)
Status: both tests pass; full suite run once before pushing
```

No assertion was weakened, and no test was skipped.
