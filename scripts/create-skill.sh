#!/usr/bin/env bash
# Create skills/war-<name>/ from a template.
set -euo pipefail

usage() { echo "Usage: $0 <name> [--template basic|advanced]"; echo "Creates skills/war-<name>/ (the war- prefix is added if missing)."; }
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
name=""; template="basic"
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --template) [[ $# -ge 2 ]] || { usage >&2; exit 64; }; template="$2"; shift 2 ;;
    -*) usage >&2; exit 64 ;;
    *) name="$1"; shift ;;
  esac
done
[[ -n "$name" ]] || { usage >&2; exit 64; }
case "$template" in basic|advanced) ;; *) echo "Unknown template: $template" >&2; exit 64 ;; esac
[[ "$name" == war-* ]] || name="war-$name"
if [[ ! "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then echo "Name must be lowercase kebab-case: $name" >&2; exit 64; fi
case "$name" in *claude*|*anthropic*) echo "Name must not contain 'claude' or 'anthropic'" >&2; exit 64 ;; esac

dir="$root/skills/$name"
[[ ! -e "$dir" ]] || { echo "Skill already exists: skills/$name" >&2; exit 1; }
mkdir -p "$dir"
cp -R "$root/templates/$template-skill/." "$dir/"
sed -i.bak "s/^name:.*/name: $name/" "$dir/SKILL.md" && rm -f "$dir/SKILL.md.bak"
sed -i.bak "s/^# Example .*/# $name/" "$dir/SKILL.md" && rm -f "$dir/SKILL.md.bak"
rm -f "$dir/README.md"

echo "Created skills/$name (template: $template)"
echo "Next steps:"
echo "  1. Edit skills/$name/SKILL.md (description: what it does and when to use it)."
echo "  2. scripts/validate-skill.sh skills/$name"
echo "  3. scripts/install-skill.sh $name   # try it locally"
echo "  4. scripts/package-skill.sh skills/$name   # zip for claude.ai"
