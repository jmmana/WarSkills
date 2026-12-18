#!/usr/bin/env bash
# Smoke test for war-test-triage: affected-tests.sh and summarize-log.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
affected="$PWD/skills/war-test-triage/scripts/affected-tests.sh"
summarize="$PWD/skills/war-test-triage/scripts/summarize-log.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL war-test-triage: $*" >&2; exit 1; }

bash "$affected" --help | grep -q 'Usage' || fail "affected --help"
bash "$summarize" --help | grep -q 'Usage' || fail "summarize --help"
rc=0; bash "$affected" --bogus >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "affected bad option should exit 64, got $rc"
rc=0; bash "$summarize" --max 0 >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "summarize bad --max should exit 64, got $rc"
rc=0; bash "$summarize" "$tmp/missing.log" >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "summarize missing file should exit 64, got $rc"

# affected-tests: fixtures in a temporary tree.
proj="$tmp/proj"; mkdir -p "$proj/src" "$proj/tests" "$proj/src/__tests__" "$proj/node_modules/x"
cd "$proj"
touch src/foo.ts src/foo.test.ts src/bar.ts src/bar.spec.ts src/baz.ts src/__tests__/baz.ts
touch src/qux.ts
touch calc.py test_calc.py util.py util_test.py
touch Report.cs ReportTests.cs Mailer.cs MailerTest.cs
touch chart.dart chart_test.dart
touch node_modules/x/foo.test.ts
out="$(bash "$affected" src/foo.ts src/bar.ts src/baz.ts calc.py util.py Report.cs Mailer.cs chart.dart 2>&1)" || fail "all sources have tests, expected exit 0: $out"
for expected in src/foo.test.ts src/bar.spec.ts src/__tests__/baz.ts test_calc.py util_test.py ReportTests.cs MailerTest.cs chart_test.dart; do
  printf '%s\n' "$out" | grep -qx -- "$expected" || fail "missing $expected in: $out"
done
printf '%s\n' "$out" | grep -q node_modules && fail "node_modules listed"
rc=0; bash "$affected" src/qux.ts >"$tmp/o" 2>"$tmp/e" || rc=$?
[[ $rc -eq 1 ]] || fail "source without test should exit 1, got $rc"
grep -q 'src/qux.ts:1: no-test:' "$tmp/e" || fail "no-test message"
[[ "$(bash "$affected" src/foo.test.ts)" == "src/foo.test.ts" ]] || fail "test file should map to itself"

# affected-tests: git mode.
git init -q
git config user.email test@example.invalid; git config user.name test # public-ready: allow (fake test identity)
git add . && git commit -q -m init
echo "// change" >> src/foo.ts
[[ "$(bash "$affected")" == "src/foo.test.ts" ]] || fail "git mode should map the changed file"
cd - >/dev/null

# summarize-log: build a long, mixed log at runtime.
{
  echo "RUN  v1.0.0"
  for i in $(seq 1 40); do echo " ✓ src/ok$i.test.ts (1 test) 2ms"; done
  echo "FAIL  src/foo.test.ts > formats a date"
  echo "AssertionError: expected '2026-12-18' to be '18 Dec 2026'"
  echo " ❯ src/foo.test.ts:12:20"
  echo "FAIL  src/foo.test.ts > formats a date"
  echo "FAILED tests/test_calc.py::test_add - assert 3 == 4"
  echo "E       assert 3 == 4"
  echo "tests/test_calc.py:7: AssertionError"
  echo "Failed ReportTests.Builds [12 ms]"
  echo "  Error Message:"
  echo "   Assert.Equal() Failure"
  echo "   at Report.Build() in /work/Report.cs:line 42"
  echo "00:02 +3 -1: test/chart_test.dart: draws a chart [E]"
  echo "  Expected: <3>"
  echo "    Actual: <2>"
  echo "  test/chart_test.dart 14:5  main.<fn>"
  for i in $(seq 1 60); do echo "  at node_modules/lib/file.js:$i:1"; done
} > "$tmp/log"
printf '\033[31mFAIL\033[0m  src/color.test.ts > colored\n' >> "$tmp/log"
out="$(bash "$summarize" "$tmp/log")" && fail "failures found should exit 1"
out="$(bash "$summarize" "$tmp/log" || true)"
[[ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" -le 15 ]] || { printf '%s\n' "$out"; fail "output over 15 lines"; }
for needle in 'FAIL src/foo.test.ts > formats a date' 'FAIL tests/test_calc.py::test_add' 'FAIL ReportTests.Builds' \
  'ERROR AssertionError' 'src/foo.test.ts:12: failure-location' 'tests/test_calc.py:7: failure-location' 'Report.cs:42: failure-location' \
  'FAIL src/color.test.ts > colored'; do
  printf '%s\n' "$out" | grep -qF -- "$needle" || { printf '%s\n' "$out"; fail "missing: $needle"; }
done
[[ "$(printf '%s\n' "$out" | grep -cF 'FAIL src/foo.test.ts > formats a date')" -eq 1 ]] || fail "duplicates not removed"
printf '%s\n' "$out" | grep -q 'node_modules' && fail "node_modules lines kept"
printf '%s\n' "$out" | grep -q 'ok1' && fail "passing tests listed"
[[ "$(bash "$summarize" --max 5 "$tmp/log" | wc -l | tr -d ' ')" -le 5 ]] || fail "--max 5"
printf '%s\n' "FAIL  a.test.ts > one" | bash "$summarize" - >/dev/null 2>&1 && fail "stdin: a FAIL line without error should still exit 1" || true
printf 'all good\n 3 passed\n' | bash "$summarize" | grep -q 'no failures found' || fail "clean log"

echo "PASS war-test-triage"
