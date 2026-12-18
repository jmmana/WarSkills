#!/usr/bin/env bash
# Smoke test for war-naming: scripts/check-names.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
script="skills/war-naming/scripts/check-names.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL war-naming: $*" >&2; exit 1; }

bash "$script" --help | grep -q 'Usage' || fail "--help"
rc=0; bash "$script" --bogus >/dev/null 2>&1 || rc=$?
[[ $rc -eq 64 ]] || fail "unknown option should exit 64, got $rc"

mkdir "$tmp/good" "$tmp/bad"
# Clean fixtures.
cat > "$tmp/good/format-date.ts" <<'TS'
/** Formats a date as ISO text. */
export function formatDate(value: Date): string {
  const isReady = true;
  return value.toISOString() + String(isReady);
}
TS
cat > "$tmp/good/parse_config.py" <<'PY'
MAX_RETRIES = 3


def parse_config(text):
    """Parses configuration text."""
    is_valid = True
    return text if is_valid else ""
PY
cat > "$tmp/good/DateFormatter.cs" <<'CS'
public class DateFormatter
{
    /// <summary>Formats a date.</summary>
    public string FormatDate(System.DateTime value)
    {
        var isReady = true;
        return isReady ? value.ToString() : "";
    }
}
CS
cat > "$tmp/good/format_date.dart" <<'DART'
/// Formats a date.
String formatDate(DateTime value) {
  final bool isReady = true;
  return isReady ? value.toString() : '';
}
DART
bash "$script" "$tmp/good" >"$tmp/out" 2>&1 || { cat "$tmp/out"; fail "clean fixtures reported findings"; }

# Bad fixtures.
cat > "$tmp/bad/FormatDate.ts" <<'TS'
export function doStuff(btn: string) {
  const cfg = 1;
  const ready: boolean = true;
  return btn + cfg + ready;
}
TS
cat > "$tmp/bad/parse_config.py" <<'PY'
def process(data):
    tmp = 1
    active = True
    return data
PY
cat > "$tmp/bad/BadThing.cs" <<'CS'
public class BadThing
{
    public bool Ready = false;
    public void Process()
    {
        var tmp = 1;
    }
}
CS
cat > "$tmp/bad/bad_thing.dart" <<'DART'
void process() {
  var cnt = 0;
  final bool ready = true;
}
DART
rc=0; bash "$script" "$tmp/bad" >"$tmp/out" 2>/dev/null || rc=$?
[[ $rc -eq 1 ]] || fail "bad fixtures should exit 1, got $rc"
for needle in \
  'FormatDate.ts:1: file-name: error' \
  'banned-abbreviation: error: "cfg"' \
  'boolean-name: error: boolean "ready"' \
  'verb-list: warning: "doStuff"' \
  'parse_config.py:2: banned-abbreviation' \
  'boolean-name: error: boolean "active"' \
  'bad_thing.dart:2: banned-abbreviation' \
  'BadThing.cs:6: banned-abbreviation'; do
  grep -q -- "$needle" "$tmp/out" || { cat "$tmp/out"; fail "missing finding: $needle"; }
done
grep -Eq '^[^ ]+:[0-9]+: [a-z-]+: (error|warning): ' "$tmp/out" || fail "output format"

# --strict turns verb warnings into errors.
printf '%s\n' '/** Does it. */' 'export function doStuff() { return 1; }' > "$tmp/do-stuff.ts"
bash "$script" "$tmp/do-stuff.ts" >/dev/null 2>&1 || fail "warning only should exit 0"
rc=0; bash "$script" --strict "$tmp/do-stuff.ts" >/dev/null 2>&1 || rc=$?
[[ $rc -eq 1 ]] || fail "--strict should exit 1, got $rc"

# Git mode: only changed lines and new files are checked.
repo="$tmp/repo"; mkdir "$repo"
git -C "$repo" init -q
git -C "$repo" config user.email test@example.invalid # public-ready: allow (fake test identity)
git -C "$repo" config user.name test
printf '%s\n' 'export const btn = 1;' > "$repo/legacy-file.ts"
git -C "$repo" add . && git -C "$repo" commit -q -m init
printf '%s\n' 'export const cfg = 2;' > "$repo/new-file.ts"
rc=0; (cd "$repo" && bash "$OLDPWD/$script" >"$tmp/gitout" 2>&1) || rc=$?
[[ $rc -eq 1 ]] || fail "git mode should flag the new file, got $rc"
grep -q 'new-file.ts:1: banned-abbreviation' "$tmp/gitout" || fail "git mode missed new file"
grep -q 'legacy-file' "$tmp/gitout" && fail "git mode flagged untouched legacy code"
printf '%s\n' 'export const btn = 1;' 'export const label = 2;' > "$repo/legacy-file.ts"
rc=0; (cd "$repo" && bash "$OLDPWD/$script" legacy-file.ts >"$tmp/gitout2" 2>&1) || rc=$?
[[ $rc -eq 1 ]] || fail "explicit path checks every line"
git -C "$repo" add . && git -C "$repo" commit -q -m two
printf '%s\n' 'export const btn = 1;' 'export const label = 2;' 'export const val = 3;' > "$repo/legacy-file.ts"
rc=0; (cd "$repo" && bash "$OLDPWD/$script" >"$tmp/gitout3" 2>&1) || rc=$?
grep -q 'legacy-file.ts:3:' "$tmp/gitout3" || fail "changed line not flagged"
grep -q 'legacy-file.ts:1:' "$tmp/gitout3" && fail "unchanged line flagged"

echo "PASS war-naming"
