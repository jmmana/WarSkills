#!/usr/bin/env bash
# bump-version.sh: bump the version in package.json, pyproject.toml,
# *.csproj and pubspec.yaml in one pass. Exit 0 ok, 1 files disagree, 64 usage.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: bump-version.sh <major|minor|patch|X.Y.Z> [--dry-run] [path]

Finds the version in package.json ("version"), pyproject.toml (version =),
*.csproj (<Version>) and pubspec.yaml (version:, a +build suffix is kept),
under path (default: current directory, up to 3 levels deep, skipping
node_modules and .git). Prints "file: current -> new" for each file, then a
CHANGELOG section skeleton dated today. Fails (exit 1) when the files
disagree on the current version.

Options:
  --dry-run   print the plan, change nothing
  -h, --help  show this help

Exit codes: 0 ok, 1 versions disagree or no version found, 64 usage error.
USAGE
}

bump=""
dry=0
target="."
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dry-run) dry=1; shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) if [ -z "$bump" ]; then bump="$1"; else target="$1"; fi; shift ;;
  esac
done
[ -n "$bump" ] || { usage >&2; exit 64; }
[ -d "$target" ] || { echo "Not a directory: $target" >&2; exit 64; }
case "$bump" in
  major|minor|patch) ;;
  *) printf '%s' "$bump" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$' \
       || { echo "Version must be major, minor, patch or X.Y.Z" >&2; exit 64; } ;;
esac

files=$(find "$target" -maxdepth 3 -type f \( -name package.json -o -name pyproject.toml \
  -o -name '*.csproj' -o -name pubspec.yaml \) -not -path '*/node_modules/*' -not -path '*/.git/*' | sort)
[ -n "$files" ] || { echo "No version files found under $target" >&2; exit 1; }

# Prints the line pattern and value for a file: current version (no +build).
read_version() {
  local f="$1" raw=""
  case "$f" in
    */package.json) raw=$(grep -m1 -E '^[[:space:]]*"version"[[:space:]]*:' "$f" | sed -E 's/.*:[[:space:]]*"([^"]*)".*/\1/') ;;
    */pyproject.toml) raw=$(grep -m1 -E '^version[[:space:]]*=' "$f" | sed -E 's/.*=[[:space:]]*"([^"]*)".*/\1/') ;;
    *.csproj) raw=$(grep -m1 -E '<Version>' "$f" | sed -E 's/.*<Version>([^<]*)<\/Version>.*/\1/') ;;
    */pubspec.yaml) raw=$(grep -m1 -E '^version:' "$f" | sed -E 's/^version:[[:space:]]*//; s/[[:space:]]+$//') ;;
  esac
  printf '%s' "${raw%%+*}"
}

current=""
while IFS= read -r f; do
  v=$(read_version "$f")
  if [ -z "$v" ]; then echo "$f: no version found" >&2; exit 1; fi
  if [ -z "$current" ]; then current="$v"
  elif [ "$v" != "$current" ]; then
    echo "$f: version $v disagrees with $current" >&2
    exit 1
  fi
done <<< "$files"

core="${current%%-*}"
IFS=. read -r ma mi pa <<< "$core"
case "$bump" in
  major) new="$((ma + 1)).0.0" ;;
  minor) new="${ma}.$((mi + 1)).0" ;;
  patch) new="${ma}.${mi}.$((pa + 1))" ;;
  *) new="$bump" ;;
esac

apply() {
  local f="$1" tmp
  tmp=$(mktemp)
  case "$f" in
    */package.json) awk -v n="$new" '!d && /^[[:space:]]*"version"[[:space:]]*:/ { sub(/"version"[[:space:]]*:[[:space:]]*"[^"]*"/, "\"version\": \"" n "\""); d=1 } {print}' "$f" > "$tmp" ;;
    */pyproject.toml) awk -v n="$new" '!d && /^version[[:space:]]*=/ { sub(/"[^"]*"/, "\"" n "\""); d=1 } {print}' "$f" > "$tmp" ;;
    *.csproj) awk -v n="$new" '!d && /<Version>/ { sub(/<Version>[^<]*<\/Version>/, "<Version>" n "</Version>"); d=1 } {print}' "$f" > "$tmp" ;;
    */pubspec.yaml) awk -v n="$new" '!d && /^version:/ { b=""; if (match($0, /\+[^[:space:]]*/)) b=substr($0, RSTART, RLENGTH); $0="version: " n b; d=1 } {print}' "$f" > "$tmp" ;;
  esac
  cat "$tmp" > "$f"
  rm -f "$tmp"
}

while IFS= read -r f; do
  echo "$f: $current -> $new"
  [ "$dry" -eq 1 ] || apply "$f"
done <<< "$files"

today=$(date +%Y-%m-%d)
cat <<SKELETON

## [$new] - $today

### Added
-

### Changed
-

### Fixed
-
SKELETON
[ "$dry" -eq 0 ] || echo "(dry run: no file changed)" >&2
