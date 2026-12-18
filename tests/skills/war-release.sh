#!/usr/bin/env bash
# Smoke test for war-release. Run from the repo root.
set -euo pipefail
S=$PWD/skills/war-release/scripts/bump-version.sh
fail() { echo "FAIL war-release: $1" >&2; exit 1; }
bash "$S" --help >/dev/null || fail "help"
set +e; bash "$S" >/dev/null 2>&1; [ $? -eq 64 ] || fail "usage code"
bash "$S" bogus >/dev/null 2>&1; [ $? -eq 64 ] || fail "bad bump code"; set -e

d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
printf '{\n  "name": "x",\n  "version": "1.2.3",\n  "dep": {"version": "9.9.9"}\n}\n' > "$d/package.json"
printf '[project]\nname = "x"\nversion = "1.2.3"\n' > "$d/pyproject.toml"
printf '<Project><PropertyGroup><Version>1.2.3</Version></PropertyGroup></Project>\n' > "$d/app.csproj"
printf 'name: x\nversion: 1.2.3+7\n' > "$d/pubspec.yaml"

out=$(bash "$S" minor --dry-run "$d") || fail "dry run"
printf '%s' "$out" | grep -q "1.2.3 -> 1.3.0" || fail "dry output"
grep -q '"version": "1.2.3"' "$d/package.json" || fail "dry run changed a file"

out=$(bash "$S" minor "$d") || fail "bump"
printf '%s' "$out" | grep -q "^## \[1.3.0\] - $(date +%Y-%m-%d)" || fail "changelog skeleton"
grep -q '"version": "1.3.0"' "$d/package.json" || fail "package.json"
grep -q '"version": "9.9.9"' "$d/package.json" || fail "nested version touched"
grep -q 'version = "1.3.0"' "$d/pyproject.toml" || fail "pyproject"
grep -q '<Version>1.3.0</Version>' "$d/app.csproj" || fail "csproj"
grep -q 'version: 1.3.0+7' "$d/pubspec.yaml" || fail "pubspec keeps build"

bash "$S" 2.0.0 "$d" >/dev/null || fail "explicit version"
grep -q 'version = "2.0.0"' "$d/pyproject.toml" || fail "explicit"

printf 'name: x\nversion: 5.0.0\n' > "$d/pubspec.yaml"
set +e; bash "$S" patch "$d" >/dev/null 2>&1; [ $? -eq 1 ] || fail "disagree should exit 1"; set -e
echo "PASS war-release"
