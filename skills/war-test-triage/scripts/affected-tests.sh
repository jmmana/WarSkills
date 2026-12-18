#!/usr/bin/env bash
# Map changed source files to the existing test files that cover them, by naming convention.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: affected-tests.sh [--base REF] [paths...]

Prints the paths of existing test files for the changed source files, one per line.
With no paths, the changed files are those of `git diff --name-only --diff-filter=AMR REF`
(default REF is HEAD) plus untracked files. With paths, those files are used instead.
A changed file that is itself a test is printed as is.

Conventions (file name, then test name):
  foo.ts/.tsx/.js/.jsx/.mjs  foo.test.*, foo.spec.*, __tests__/foo.*
  foo.py                     test_foo.py, foo_test.py
  Foo.cs                     FooTests.cs, FooTest.cs
  foo.dart                   foo_test.dart

Source files with no matching test are reported on stderr as
file:1: no-test: message
Exit codes: 0 every changed source has a test (or nothing changed),
1 at least one changed source has no test, 64 usage error.
USAGE
}

base="HEAD"
paths=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --base) [[ $# -ge 2 ]] || { usage >&2; exit 64; }; base="$2"; shift 2 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) paths+=("$1"); shift ;;
  esac
done

changed=()
if [[ ${#paths[@]} -gt 0 ]]; then
  for p in "${paths[@]}"; do
    [[ -f "$p" ]] || { echo "Not found: $p" >&2; exit 64; }
    changed+=("$p")
  done
else
  git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repository; pass paths." >&2; exit 64; }
  while IFS= read -r f; do [[ -n "$f" && -f "$f" ]] && changed+=("$f"); done < <(git diff --name-only --diff-filter=AMR "$base" 2>/dev/null || true)
  while IFS= read -r f; do [[ -n "$f" ]] && changed+=("$f"); done < <(git ls-files --others --exclude-standard)
fi
[[ ${#changed[@]} -gt 0 ]] || exit 0

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
find . -type f \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' -o -name '*.mjs' -o -name '*.py' -o -name '*.cs' -o -name '*.dart' \) \
  -not -path '*/node_modules/*' -not -path '*/dist/*' -not -path '*/build/*' -not -path '*/.git/*' \
  -not -path '*/vendor/*' -not -path '*/bin/*' -not -path '*/obj/*' | sed 's|^\./||' | sort > "$work/index"

is_test_file() {
  case "$1" in
    *.test.*|*.spec.*|*/__tests__/*|__tests__/*|test_*.py|*_test.py|*_test.dart|*Tests.cs|*Test.cs) return 0 ;;
  esac
  return 1
}

: > "$work/found"
missing=0
for file in "${changed[@]}"; do
  file="${file#./}"
  case "$file" in
    *.ts|*.tsx|*.js|*.jsx|*.mjs|*.py|*.cs|*.dart) ;;
    *) continue ;;
  esac
  case "$file" in *.d.ts|*.min.js|*.g.cs|*.g.dart|*.freezed.dart) continue ;; esac
  if is_test_file "$file"; then echo "$file" >> "$work/found"; continue; fi
  name="$(basename "$file")"; stem="${name%.*}"; ext="${name##*.}"
  : > "$work/candidates"
  case "$ext" in
    ts|tsx|js|jsx|mjs)
      for e in ts tsx js jsx mjs; do
        printf 'name\t%s.test.%s\nname\t%s.spec.%s\nname\t__tests__/%s.%s\n' "$stem" "$e" "$stem" "$e" "$stem" "$e" >> "$work/candidates"
      done ;;
    py) printf 'name\ttest_%s.py\nname\t%s_test.py\n' "$stem" "$stem" >> "$work/candidates" ;;
    cs) printf 'name\t%sTests.cs\nname\t%sTest.cs\n' "$stem" "$stem" >> "$work/candidates" ;;
    dart) printf 'name\t%s_test.dart\n' "$stem" >> "$work/candidates" ;;
  esac
  awk -F'\t' '
    NR == FNR { c[$2] = 1; next }
    { n = split($0, parts, "/"); base = parts[n]
      if (base in c) { print; next }
      if (n >= 2 && (parts[n-1] "/" base) in c) print }' "$work/candidates" "$work/index" > "$work/hits"
  if [[ -s "$work/hits" ]]; then
    cat "$work/hits" >> "$work/found"
  else
    echo "$file:1: no-test: no test file found by naming convention" >&2
    missing=1
  fi
done
sort -u "$work/found"
[[ $missing -eq 0 ]]
