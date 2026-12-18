#!/usr/bin/env bash
# shellcheck disable=SC2016
# Smoke test for war-reuse-first: find-similar.sh and build-catalog.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
find_script="$PWD/skills/war-reuse-first/scripts/find-similar.sh"
catalog_script="$PWD/skills/war-reuse-first/scripts/build-catalog.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL war-reuse-first: $*" >&2; exit 1; }

bash "$find_script" --help | grep -q 'Usage' || fail "find-similar --help"
bash "$catalog_script" --help | grep -q 'Usage' || fail "build-catalog --help"
rc=0; bash "$find_script" >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "find-similar without query should exit 64, got $rc"
rc=0; bash "$catalog_script" --bogus >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "build-catalog bad option should exit 64, got $rc"

src="$tmp/src"; mkdir -p "$src/lib" "$src/node_modules/x"
cat > "$src/lib/format-date.ts" <<'TS'
/** Formats a date as ISO text. */
export function formatDate(value: Date): string {
  return value.toISOString();
}
TS
cat > "$src/lib/parse-config.ts" <<'TS'
/**
 * Parses configuration text into an object.
 * Extra details.
 */
export const parseConfig = (text: string) => JSON.parse(text);
TS
cat > "$src/lib/validate_tax_id.py" <<'PY'
def validate_tax_id(value):
    """Checks that a tax id has a valid shape."""
    return len(value) > 5
PY
cat > "$src/lib/DateFormatter.cs" <<'CS'
public class DateFormatter
{
    /// <summary>Formats a date for display.</summary>
    public string FormatDisplayDate(System.DateTime value) { return value.ToString(); }
}
CS
cat > "$src/lib/format_text.dart" <<'DART'
/// Formats text for display.
String formatText(String value) {
  return value.trim();
}
DART
echo 'export function formatSkipped() { return 1; }' > "$src/node_modules/x/ignored.ts"
cat > "$src/app.ts" <<'TS'
import { formatDate } from './lib/format-date';
export const render = () => formatDate(new Date());
TS
cat > "$src/lib/format-date.test.ts" <<'TS'
test('x', () => formatDate(new Date()));
TS

out="$(bash "$find_script" "format date" "$src")" || fail "format date should match"
printf '%s\n' "$out" | grep -q 'format-date.ts:2 formatDate 100' || { printf '%s\n' "$out"; fail "formatDate should score 100"; }
printf '%s\n' "$out" | grep -q 'formatText' || fail "partial match formatText missing"
printf '%s\n' "$out" | grep -q 'formatSkipped' && fail "node_modules not skipped"
bash "$find_script" "validate_tax_id" "$src" | grep -q 'validate_tax_id.py:1 validate_tax_id 100' || fail "python match"
bash "$find_script" "parseConfig" "$src" | grep -q 'parse-config.ts:5 parseConfig' || fail "arrow function match"
bash "$find_script" "formatDisplayDate" "$src" | grep -q 'DateFormatter.cs:4 FormatDisplayDate' || fail "C# match"
bash "$find_script" "tax shape" "$src" | grep -q 'validate_tax_id' || fail "doc comment match"
[[ "$(bash "$find_script" "format" "$src" --top 1 | wc -l | tr -d ' ')" -eq 1 ]] || fail "--top"
rc=0; bash "$find_script" "zzz qqq" "$src" >/dev/null 2>&1 || rc=$?
[[ $rc -eq 1 ]] || fail "no match should exit 1, got $rc"

catalog="$tmp/CATALOG.md"
bash "$catalog_script" "$src" --out "$catalog" 2>/dev/null || fail "build-catalog"
grep -q '^| Function | Location | What it does | Used by |' "$catalog" || fail "catalog header"
grep -q '`formatDate` .*Formats a date as ISO text. | 2 |' "$catalog" || { cat "$catalog"; fail "formatDate row or used-by count"; }
grep -q '`parseConfig` .*Parses configuration text into an object. | 0 |' "$catalog" || { cat "$catalog"; fail "parseConfig row"; }
grep -q 'formatSkipped' "$catalog" && fail "catalog included node_modules"
grep -q 'ignored' "$catalog" && fail "catalog included ignored file"
grep -q '`validate_tax_id`' "$catalog" || fail "python row"

echo "PASS war-reuse-first"
