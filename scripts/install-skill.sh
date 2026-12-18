#!/usr/bin/env bash
# Install one or all skills into a skills directory.
set -euo pipefail

usage() {
  echo "Usage: $0 <name>|--all [--project] [--target DIR] [--force]"
  echo "  default target: ~/.claude/skills; --project: ./.claude/skills; --target: any directory."
  echo "  Refuses to overwrite an installed skill without --force."
}
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
name=""; all=0; force=0; target="$HOME/.claude/skills"
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --all) all=1; shift ;;
    --force) force=1; shift ;;
    --project) target="$PWD/.claude/skills"; shift ;;
    --target) [[ $# -ge 2 ]] || { usage >&2; exit 64; }; target="$2"; shift 2 ;;
    -*) usage >&2; exit 64 ;;
    *) name="$1"; shift ;;
  esac
done
[[ $all -eq 1 || -n "$name" ]] || { usage >&2; exit 64; }

if [[ $all -eq 1 ]]; then
  names=(); for d in "$root"/skills/*/; do [[ -f "$d/SKILL.md" ]] && names+=("$(basename "$d")"); done
else
  [[ "$name" == war-* ]] || name="war-$name"
  names=("$name")
fi
[[ ${#names[@]} -gt 0 ]] || { echo "No skills found" >&2; exit 1; }

mkdir -p "$target"
for n in "${names[@]}"; do
  src="$root/skills/$n"; dest="$target/$n"
  [[ -f "$src/SKILL.md" ]] || { echo "Skill not found: $n" >&2; exit 1; }
  if [[ -e "$dest" ]]; then
    [[ $force -eq 1 ]] || { echo "Already installed: $dest (use --force to overwrite)" >&2; exit 1; }
    rm -rf "$dest"
  fi
  cp -R "$src" "$dest"
  echo "Installed $dest"
done
