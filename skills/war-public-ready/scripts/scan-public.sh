#!/usr/bin/env bash
# scan-public.sh: scan a repository for things that should not go public.
# Output: file:line: rule: masked-match. Exit 0 clean, 1 findings, 64 usage.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: scan-public.sh [--deny-file FILE] [--allow-file FILE] [path]

Scans git-tracked files (or every file under path when it is not a git
repo) for: private key headers, AWS access key ids, GitHub tokens, Slack
tokens, sk- style API keys, generic key/secret/token/password assignments,
personal emails, absolute home paths and words from a deny list.
Missing LICENSE, README and SECURITY files are warnings (not findings).

Options:
  --deny-file FILE   words to flag, one per line, case-insensitive
                     (default: .public-deny inside path, if it exists)
  --allow-file FILE  extended regexes; a match that fits one is ignored
                     (default: .public-allow inside path, if it exists)
  -h, --help         show this help

A line containing "public-ready: allow" is skipped. Matches are masked.
Exit codes: 0 clean, 1 findings, 64 usage error.
USAGE
}

deny_file=""
allow_file=""
target="."
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --deny-file) [ $# -ge 2 ] || { usage >&2; exit 64; }; deny_file="$2"; shift 2 ;;
    --allow-file) [ $# -ge 2 ] || { usage >&2; exit 64; }; allow_file="$2"; shift 2 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) target="$1"; shift ;;
  esac
done
[ -d "$target" ] || { echo "Not a directory: $target" >&2; exit 64; }
cd "$target"

[ -n "$deny_file" ] || { [ -f .public-deny ] && deny_file=".public-deny"; } || true
[ -n "$allow_file" ] || { [ -f .public-allow ] && allow_file=".public-allow"; } || true
[ -z "$deny_file" ] || [ -f "$deny_file" ] || { echo "No such file: $deny_file" >&2; exit 64; }
[ -z "$allow_file" ] || [ -f "$allow_file" ] || { echo "No such file: $allow_file" >&2; exit 64; }

# Patterns are split into pieces so this file does not match its own rules.
home_a="/Us""ers/[A-Za-z0-9._-]+/"
home_b="/ho""me/[A-Za-z0-9._-]+/"
# shellcheck disable=SC1003
home_c='C:\\Us'"ers"'\\'
rules=(
  "private-key|-----BEGIN ([A-Z]+ )?PRIVATE KEY"
  "aws-key-id|(AK|AS)IA[0-9A-Z]{16}"
  "github-token|gh[pousr]_[A-Za-z0-9]{20,}"
  "slack-token|xox[baprs]-[A-Za-z0-9-]{10,}"
  "api-key|sk-[A-Za-z0-9_-]{20,}"
  "generic-secret|(api_?key|secret|token|password)[\"']?[[:space:]]*[:=][[:space:]]*[\"'][^\"' ]{8,}[\"']"
  "email|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
  "home-path|($home_a|$home_b|$home_c)"
)

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  files=$(git ls-files)
else
  files=$(find . -type f -not -path '*/.git/*' -not -path '*/node_modules/*' | sed 's|^\./||')
fi

mask() {
  local s="$1"
  if [ "${#s}" -le 6 ]; then echo "***"; else echo "${s:0:4}***(${#s} chars)"; fi
}

allowed() {
  local match="$1" line="$2"
  case "$line" in *"public-ready: allow"*) return 0 ;; esac
  if [ -n "$allow_file" ]; then
    while IFS= read -r re; do
      [ -n "$re" ] || continue
      case "$re" in \#*) continue ;; esac
      if printf '%s' "$match" | grep -qE -- "$re"; then return 0; fi
    done < "$allow_file"
  fi
  return 1
}

email_ok() {
  case "$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')" in
    *noreply*|*@example.com|*@example.org) return 0 ;;
  esac
  return 1
}

count=0
report() { echo "$1:$2: $3: $4"; count=$((count + 1)); }

while IFS= read -r f; do
  [ -f "$f" ] || continue
  case "$f" in "$deny_file"|"$allow_file") continue ;; esac
  for rule in "${rules[@]}"; do
    name="${rule%%|*}"
    re="${rule#*|}"
    while IFS=: read -r n match; do
      [ -n "$n" ] || continue
      line=$(sed -n "${n}p" "$f")
      allowed "$match" "$line" && continue
      if [ "$name" = "email" ] && email_ok "$match"; then continue; fi
      report "$f" "$n" "$name" "$(mask "$match")"
    done < <(grep -nIEo -- "$re" "$f" 2>/dev/null || true)
  done
  if [ -n "$deny_file" ]; then
    while IFS= read -r word; do
      [ -n "$word" ] || continue
      case "$word" in \#*) continue ;; esac
      while IFS=: read -r n match; do
        [ -n "$n" ] || continue
        line=$(sed -n "${n}p" "$f")
        allowed "$match" "$line" && continue
        report "$f" "$n" "deny-list" "$(mask "$match")"
      done < <(grep -nIiFo -- "$word" "$f" 2>/dev/null || true)
    done < "$deny_file"
  fi
done <<< "$files"

for name in LICENSE README SECURITY; do
  if ! printf '%s\n' "$files" | grep -qiE "^(.*/)?${name}(\\.[A-Za-z]+)?$"; then
    echo "WARNING: missing $name file" >&2
  fi
done

if [ "$count" -gt 0 ]; then
  echo "$count finding(s)" >&2
  exit 1
fi
echo "clean"
