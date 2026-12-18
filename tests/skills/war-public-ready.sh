#!/usr/bin/env bash
# Smoke test for war-public-ready. Run from the repo root.
set -euo pipefail
S=skills/war-public-ready/scripts/scan-public.sh
fail() { echo "FAIL war-public-ready: $1" >&2; exit 1; }
bash "$S" --help >/dev/null || fail "help"
set +e; bash "$S" --bogus >/dev/null 2>&1; [ $? -eq 64 ] || fail "usage code"; set -e

d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
printf 'hello\n' > "$d/README.md"; printf 'MIT\n' > "$d/LICENSE"; printf 'sec\n' > "$d/SECURITY.md"
bash "$S" "$d" >/dev/null 2>&1 || fail "clean repo should exit 0"

aws="AKIA""ABCDEFGHIJKLMNOP"
gh="ghp""_abcdefghijklmnopqrstuvwxyz0123456789"
home="/Us""ers/someone/project"
mail="person""@corp-mail.net"
{
  echo "key = $aws"
  echo "t = $gh"
  echo "path $home"
  echo "mail $mail"
  echo "-----BEGIN RSA PRIV""ATE KEY-----"
  echo "password = \"hunter2hunter2\""
  echo "ok noreply""@example.com"
  echo "skip $aws # public-ready: allow"
  echo "internal-codename here"
} > "$d/app.txt"
printf 'internal-codename\n' > "$d/deny.txt"
set +e; out=$(bash "$S" --deny-file "$d/deny.txt" "$d" 2>&1); code=$?; set -e
[ "$code" -eq 1 ] || fail "findings should exit 1 (got $code)"
for r in aws-key-id github-token home-path email private-key generic-secret deny-list; do
  printf '%s' "$out" | grep -q ": $r:" || fail "missing rule $r"
done
printf '%s' "$out" | grep -q "$aws" && fail "match not masked"
printf '%s' "$out" | grep -q "app.txt:8:" && fail "allow marker ignored"
printf '%s' "$out" | grep -q "app.txt:7:" && fail "noreply flagged"
printf '%s\n' "$aws" > "$d/allow.txt"
rm "$d/deny.txt"
set +e; bash "$S" --allow-file "$d/allow.txt" "$d" 2>&1 | grep -q "aws-key-id"; r=$?; set -e
[ "$r" -ne 0 ] || fail "allow file ignored"
# the skill passes its own scan
bash "$S" skills/war-public-ready >/dev/null 2>&1 || fail "skill fails its own scan"
echo "PASS war-public-ready"
