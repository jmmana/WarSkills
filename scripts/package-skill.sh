#!/usr/bin/env bash
# Package a skill folder as dist/<name>.zip (folder at the zip root).
set -euo pipefail

usage() { echo "Usage: $0 <skill-dir> [--out DIR]"; echo "Creates DIR/<name>.zip (default DIR: dist)."; }
dir=""; out="dist"
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --out) [[ $# -ge 2 ]] || { usage >&2; exit 64; }; out="$2"; shift 2 ;;
    -*) usage >&2; exit 64 ;;
    *) dir="${1%/}"; shift ;;
  esac
done
[[ -n "$dir" && -f "$dir/SKILL.md" ]] || { usage >&2; exit 64; }
command -v zip >/dev/null || { echo "zip is required" >&2; exit 1; }
mkdir -p "$out"
out="$(cd "$out" && pwd)"
name="$(basename "$dir")"
archive="$out/$name.zip"
rm -f "$archive"
(cd "$(dirname "$dir")" && zip -qr "$archive" "$name" -x '*.DS_Store')
echo "Created $archive"
