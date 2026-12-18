#!/usr/bin/env bash
# Validate one skill directory against the Agent Skills rules used by WarSkills.
set -euo pipefail

usage() { echo "Usage: $0 <skill-dir>"; echo "Checks SKILL.md frontmatter: name, description, folder match, reserved words, secrets."; }
case "${1:-}" in -h|--help) usage; exit 0 ;; esac

path="${1:-}"
fail() { echo "ERROR: $*" >&2; exit 1; }
[[ -n "$path" ]] || { usage >&2; exit 64; }
path="${path%/}"
file="$path/SKILL.md"
[[ -f "$file" ]] || fail "SKILL.md not found: $file"
head -n 1 "$file" | grep -qx -- '---' || fail "missing YAML frontmatter"

# Frontmatter only (between the first two --- lines).
front=$(awk 'NR==1{next} /^---[[:space:]]*$/{exit} {print}' "$file")

name=$(printf '%s\n' "$front" | sed -n 's/^name:[[:space:]]*//p' | head -n1 | tr -d '\r"'"'"' ')
[[ -n "$name" ]] || fail "missing name"
[[ ${#name} -le 64 ]] || fail "name longer than 64 characters"
[[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "name must be lowercase letters, digits and hyphens"
case "$name" in *claude*|*anthropic*) fail "name must not contain 'claude' or 'anthropic' (reserved words)" ;; esac
[[ "$(basename "$path")" == "$name" || "$name" == example-* ]] || fail "folder and name do not match"

# Description: inline value or folded/literal block.
desc=$(printf '%s\n' "$front" | awk '
  /^description:/ { sub(/^description:[[:space:]]*/, ""); if ($0 !~ /^[>|][-+]?[[:space:]]*$/) out=$0; on=1; next }
  on && /^[[:space:]]+/ { sub(/^[[:space:]]+/, ""); out = out (out==""?"":" ") $0; next }
  on { on=0 }
  END { print out }' | tr -d '\r')
[[ -n "${desc// /}" ]] || fail "missing description"
[[ ${#desc} -le 1024 ]] || fail "description longer than 1024 characters (${#desc})"

if grep -RInE 'BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}' "$path" --exclude=SKILL.md; then
  fail "possible secret detected"
fi
printf 'Valid skill: %s\n' "$path"
