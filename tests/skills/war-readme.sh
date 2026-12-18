#!/usr/bin/env bash
# Smoke test for war-readme. Run from the repo root.
set -euo pipefail
S=$PWD/skills/war-readme/scripts/check-readme.sh
fail() { echo "FAIL war-readme: $1" >&2; exit 1; }
bash "$S" --help >/dev/null || fail "help"
set +e; bash "$S" --bogus >/dev/null 2>&1; [ $? -eq 64 ] || fail "usage code"; set -e

d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fence='```'
cat > "$d/README.md" <<DOC
<div align="center">

# demo

One line tagline.

[![CI](https://img.shields.io/badge/ci-passing-green)](https://example.com)

[English](README.md) | [Espanol](README.es.md)

</div>

## Install

${fence}bash
npm install demo
${fence}

## Usage

See [the guide](docs/guide.md).

## License

Apache-2.0, see [LICENSE](LICENSE).
DOC
mkdir -p "$d/docs"; : > "$d/docs/guide.md"; : > "$d/LICENSE"
sed 's/Install/Instalar/; s/Usage/Uso/; s/One line tagline./Una linea./' "$d/README.md" > "$d/README.es.md"
bash "$S" "$d/README.md" >/dev/null 2>&1 || fail "good readme should pass"

mkdir "$d/bad"
printf '# bare\n\nTODO write this\n\nSee [x](missing.md)\n' > "$d/bad/README.md"
set +e; out=$(bash "$S" "$d/bad/README.md" 2>&1); code=$?; set -e
[ "$code" -eq 1 ] || fail "bad readme should exit 1"
for r in badge install usage license links placeholder; do
  printf '%s' "$out" | grep -q ": $r:" || fail "missing rule $r"
done

# pair drift: drop a heading from the translation
grep -v '^## Uso' "$d/README.es.md" > "$d/x" && mv "$d/x" "$d/README.es.md"
set +e; out=$(bash "$S" "$d/README.md" 2>&1); code=$?; set -e
[ "$code" -eq 1 ] || fail "pair drift should exit 1"
printf '%s' "$out" | grep -q ": pair:" || fail "pair rule"
echo "PASS war-readme"
