#!/usr/bin/env bash
# Check file, function, variable, boolean and constant names in new or changed code.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: check-names.sh [--base REF] [--strict] [paths...]

Checks naming in TypeScript/JavaScript, Python, C# and Dart files.
With no paths, checks only code changed against REF (default HEAD):
files from `git diff --name-only --diff-filter=AMR` plus untracked files,
and within tracked files only the added or changed lines.
With paths (files or folders), checks every line of them.

Options:
  --base REF   compare against REF (default HEAD)
  --strict     a function whose first word is not an approved verb is an error
  -h, --help   show this help

Output: file:line: rule: message  (messages start with "error:" or "warning:")
Exit codes: 0 clean (warnings allowed), 1 errors found, 64 usage error.
Approved verbs come from ../references/approved-verbs.md.
USAGE
}

base="HEAD"
strict=0
paths=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --base) [[ $# -ge 2 ]] || { usage >&2; exit 64; }; base="$2"; shift 2 ;;
    --strict) strict=1; shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) paths+=("$1"); shift ;;
  esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
verbs_file="$script_dir/../references/approved-verbs.md"
[[ -f "$verbs_file" ]] || { echo "Missing $verbs_file" >&2; exit 64; }
verbs="$(awk '/^## Approved/{on=1;next} /^## /{on=0} on && /^\| `[a-z]+`/{v=$2; gsub(/`/,"",v); printf "%s ", v}' "$verbs_file")"

read -r -d '' AWK_PROGRAM <<'AWK_END' || true
function inrange(n,   i) {
  if (RANGES == "all") return 1
  for (i = 1; i <= nr; i++) if (n >= lo[i] && n <= hi[i]) return 1
  return 0
}
function emit(n, rule, sev, msg) {
  if (!inrange(n)) return
  printf "%s:%d: %s: %s: %s\n", FILE, n, rule, sev, msg
}
function trimmed(s) { sub(/^[[:space:]]+/, "", s); return s }
function ident_after(line, kw,   s) {
  if (match(line, "(^|[^A-Za-z0-9_$])" kw "[[:space:]]+[A-Za-z_$][A-Za-z0-9_$]*")) {
    s = substr(line, RSTART, RLENGTH); sub(/^.*[[:space:]]/, "", s); return s
  }
  return ""
}
# Splits an identifier into lowercase words in W[1..n]; returns n.
function split_words(name,   i, c, p, cur, n, nx) {
  n = 0; cur = ""; p = ""
  for (i = 1; i <= length(name); i++) {
    c = substr(name, i, 1); nx = substr(name, i + 1, 1)
    if (c == "_" || c == "$" || c == "-") { if (cur != "") { W[++n] = cur; cur = "" } ; p = c; continue }
    if (c ~ /[A-Z]/ && cur != "" && (p ~ /[a-z0-9]/ || (p ~ /[A-Z]/ && nx ~ /[a-z]/))) { W[++n] = cur; cur = "" }
    cur = cur tolower(c); p = c
  }
  if (cur != "") W[++n] = cur
  return n
}
function join_words(name, sep,   n, i, s) {
  n = split_words(name); s = ""
  for (i = 1; i <= n; i++) s = s (i > 1 ? sep : "") W[i]
  return s
}
function check_words(line, name, kind,   n, i) {
  n = split_words(name)
  for (i = 1; i <= n; i++)
    if (index(" " BANNED " ", " " W[i] " ")) {
      emit(line, "banned-abbreviation", "error", "\"" W[i] "\" in " kind " name \"" name "\"; use the full word")
      return
    }
}
function check_verb(line, name,   n, first) {
  if (name ~ /^__/) return
  sub(/^_+/, "", name)
  n = split_words(name); first = W[1]
  if (first == "") return
  if (index(" " VERBS " ", " " first " ")) return
  if (index(" " VAGUE " ", " " first " ") && n == 1) {
    emit(line, "verb-list", STRICT ? "error" : "warning", "\"" name "\" is a bare vague verb; use approved verb + object")
    return
  }
  emit(line, "verb-list", STRICT ? "error" : "warning", "\"" name "\" does not start with an approved verb (see references/approved-verbs.md)")
}
function check_bool(line, name,   n) {
  sub(/^_+/, "", name)
  n = split_words(name)
  if (!index(" is has can should ", " " W[1] " "))
    emit(line, "boolean-name", "error", "boolean \"" name "\" must read as a question: is/has/can/should")
}
function check_docs(idx, name,   j, t) {
  j = idx - 1
  while (j >= 1 && (trimmed(L[j]) == "" || trimmed(L[j]) ~ /^(@[A-Za-z]|\[[A-Za-z])/)) j--
  t = (j >= 1) ? trimmed(L[j]) : ""
  if (LANG == "ts" || LANG == "cs") { if (t ~ /\*\/[[:space:]]*$/ || t ~ /^\/\/\//) return }
  if (LANG == "dart") { if (t ~ /^\/\/\// || t ~ /\*\/[[:space:]]*$/) return }
  emit(idx, "doc-comment", "warning", "function \"" name "\" has no one-line doc comment")
}
function check_py_docs(idx, name,   j, t, k) {
  for (j = idx; j <= idx + 12 && j <= N; j++) if (L[j] ~ /:[[:space:]]*(#.*)?$/) break
  k = j + 1
  while (k <= N && trimmed(L[k]) == "") k++
  t = (k <= N) ? trimmed(L[k]) : ""
  if (t ~ /^[rRuUbB]?("""|'''|"|')/) return
  emit(idx, "doc-comment", "warning", "function \"" name "\" has no docstring")
}
function check_const_case(line, name, lang) {
  if (name !~ /^[A-Z][A-Z0-9_]*$/)
    emit(line, "constant-case", "warning", "module-level constant \"" name "\" should be UPPER_SNAKE")
}
function register_func(line, name, top,   file_base) {
  if (top) { nfun++; funname[nfun] = name; funline[nfun] = line }
}
BEGIN {
  BANNED = "btn cfg tmp val obj arr str idx cnt msg err usr pwd"
  VAGUE = "do process manage handle perform make change fix"
  KW = " if for while switch catch return else new await using lock foreach yield throw case do typeof "
  nr = 0
  if (RANGES != "all") {
    n = split(RANGES, rs, ",")
    for (i = 1; i <= n; i++) { split(rs[i], ab, "-"); lo[++nr] = ab[1] + 0; hi[nr] = ab[2] + 0 }
  }
  ext = FILE; sub(/^.*\./, "", ext)
  LANG = (ext == "py") ? "py" : (ext == "cs") ? "cs" : (ext == "dart") ? "dart" : "ts"
  N = 0; nfun = 0; nother = 0
}
{ L[++N] = $0 }
END {
  # File name.
  base = FILE; sub(/^.*\//, "", base); stem = base; sub(/\.[^.]*$/, "", stem)
  if (LANG == "ts") { sub(/\.(test|spec|stories|config|e2e)$/, "", stem) }
  if (LANG == "cs") { sub(/\..*$/, "", stem) }
  skipname = (stem ~ /^(index|main|setup|conftest|__init__|__main__|Program)$/ || stem ~ /^[_.+\[]/)
  if (!skipname) {
    if ((LANG == "ts" && stem !~ /^[a-z0-9]+(-[a-z0-9]+)*$/) ) emit(1, "file-name", "error", "file \"" base "\" should be kebab-case (format-date.ts)")
    if ((LANG == "py" || LANG == "dart") && stem !~ /^[a-z0-9]+(_[a-z0-9]+)*$/) emit(1, "file-name", "error", "file \"" base "\" should be snake_case (format_date." ext ")")
    if (LANG == "cs" && stem !~ /^[A-Z][A-Za-z0-9]*$/) emit(1, "file-name", "error", "file \"" base "\" should be PascalCase named after its type (DateFormatter.cs)")
  }
  incomment = 0
  for (i = 1; i <= N; i++) {
    line = L[i]; t = trimmed(line)
    if (LANG != "py") {
      if (incomment) { if (t ~ /\*\//) incomment = 0; continue }
      if (t ~ /^\/\*/ && t !~ /\*\//) { incomment = 1; continue }
      if (t ~ /^\/\//) continue
    } else if (t ~ /^#/) continue
    top = (line ~ /^[^[:space:]]/)
    name = ""; kind = ""
    if (LANG == "ts") {
      if (line ~ /(^|[[:space:]])function[[:space:]*]+[A-Za-z_$]/) {
        tmp = line; gsub(/\*/, " ", tmp); name = ident_after(tmp, "function"); kind = "func"
        exported = (line ~ /^export/)
        if (top) { fnum_top++; if (exported) fnum_exp++ }
      } else if (match(line, /^[[:space:]]*(export[[:space:]]+)?(const|let|var)[[:space:]]+[A-Za-z_$][A-Za-z0-9_$]*/)) {
        s = substr(line, RSTART, RLENGTH); sub(/^.*[[:space:]]/, "", s); name = s
        rhs = line; sub(/^[^=]*=[[:space:]]*/, "", rhs)
        if (line ~ /=>/ || rhs ~ /^(async[[:space:]]+)?function/) kind = "func"
        else if (line ~ /:[[:space:]]*boolean[[:space:]]*[=;]/ || rhs ~ /^(true|false)[[:space:]]*;?[[:space:]]*$/) kind = "bool"
        else kind = "var"
        if (top && kind == "func") { fnum_top++; if (line ~ /^export/) fnum_exp++ }
        if (top && line ~ /^(export[[:space:]]+)?const/ && rhs ~ /^(-?[0-9][0-9._]*|"[^"]*"|'[^']*')[[:space:]]*;?[[:space:]]*$/) check_const_case(i, name, "ts")
      } else if (match(line, /^(export[[:space:]]+)?(default[[:space:]]+)?(abstract[[:space:]]+)?class[[:space:]]+[A-Za-z_$][A-Za-z0-9_$]*/)) {
        name = ident_after(line, "class"); kind = "type"; fnum_cls++
      }
      if (kind == "func" && !top) kind = "nested"
      if (kind == "func" && name != "" && top) { exp_name = name; exp_line = i }
    } else if (LANG == "py") {
      if (line ~ /^[[:space:]]*(async[[:space:]]+)?def[[:space:]]+[A-Za-z_]/) {
        name = ident_after(line, "def"); kind = "func"
        if (top && name !~ /^_/) { fnum_exp++; exp_name = name; exp_line = i }
        if (top) fnum_top++
      } else if (line ~ /^[[:space:]]*class[[:space:]]+[A-Za-z_]/) { name = ident_after(line, "class"); kind = "type"; fnum_cls++ }
      else if (match(line, /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(:[[:space:]]*[A-Za-z_\[\], .]+)?=[^=]/) || match(line, /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*:[[:space:]]*bool[[:space:]]*$/)) {
        s = substr(line, RSTART, RLENGTH); sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]*[:=].*$/, "", s); name = s
        rhs = line; sub(/^[^=]*=[[:space:]]*/, "", rhs)
        if (line ~ /:[[:space:]]*bool/ || rhs ~ /^(True|False)[[:space:]]*(#.*)?$/) kind = "bool"; else kind = "var"
        if (top && rhs ~ /^(-?[0-9][0-9._]*|"[^"]*"|'[^']*')[[:space:]]*(#.*)?$/ && name !~ /^__/) check_const_case(i, name, "py")
        if (name ~ /^(self|cls)$/) { kind = ""; name = "" }
      }
    } else if (LANG == "cs") {
      if (line ~ /(^|[[:space:]])(class|struct|interface|enum|record)[[:space:]]+[A-Za-z_]/ && line !~ /=/) {
        for (k = 1; k <= 5; k++) { split("class struct interface enum record", kws, " "); nm = ident_after(line, kws[k]); if (nm != "") { name = nm; break } }
        kind = "type"; fnum_cls++
      } else if (line ~ /^[[:space:]]*(public|private|protected|internal|static)/ && line ~ /\(/ && line !~ /(=|[[:space:]]new[[:space:]])/ && line !~ /^[[:space:]]*(public|private|protected|internal)[[:space:]]+(const|readonly)/) {
        pre = line; sub(/\(.*$/, "", pre); sub(/[[:space:]]+$/, "", pre)
        nt = split(pre, tok, /[[:space:]]+/); cnt = 0; last = ""
        for (k = 1; k <= nt; k++) {
          if (tok[k] == "" || index(" public private protected internal static async override virtual sealed abstract readonly extern unsafe new partial ", " " tok[k] " ")) continue
          cnt++; last = tok[k]; lasttype = (cnt == 1) ? tok[k] : lasttype
        }
        if (cnt >= 2) { name = last; kind = "func"; if (lasttype ~ /^(bool|Task<bool>)$/) kind = "func" }
      } else if (match(line, /(^|[[:space:]])bool[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*[=;{]/)) {
        s = substr(line, RSTART, RLENGTH); sub(/[[:space:]]*[=;{]$/, "", s); sub(/^.*[[:space:]]/, "", s); name = s; kind = "bool"
      } else if (line ~ /^[[:space:]]*private[[:space:]]/ && line !~ /\(/ && match(line, /[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(=[^=>]|;)/)) {
        s = substr(line, RSTART, RLENGTH); sub(/[[:space:]]*[=;].*$/, "", s)
        if (s !~ /^_/ && line !~ /(const|static)[[:space:]]/ ) emit(i, "private-name", "warning", "private field \"" s "\" should be _camelCase")
        name = s; kind = "var"
      } else if (match(line, /(^|[[:space:]])var[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=/)) {
        s = substr(line, RSTART, RLENGTH); sub(/[[:space:]]*=$/, "", s); sub(/^.*[[:space:]]/, "", s); name = s; kind = "var"
      }
    } else if (LANG == "dart") {
      if (line ~ /^[[:space:]]*(abstract[[:space:]]+)?(class|mixin|enum|extension)[[:space:]]+[A-Za-z_]/) {
        for (k = 1; k <= 4; k++) { split("class mixin enum extension", kws, " "); nm = ident_after(line, kws[k]); if (nm != "") { name = nm; break } }
        kind = "type"; fnum_cls++
      } else if (match(line, /^[[:space:]]*(static[[:space:]]+)?[A-Za-z_][A-Za-z0-9_<>?, ]*[[:space:]]+[a-z_][A-Za-z0-9_]*[[:space:]]*\(/) && (line ~ /\{[[:space:]]*$/ || line ~ /=>/)) {
        pre = substr(line, RSTART, RLENGTH); sub(/\([[:space:]]*$/, "", pre); sub(/[[:space:]]+$/, "", pre)
        nt = split(pre, tok, /[[:space:]]+/); name = tok[nt]; first = tok[nt - 1]
        if (index(KW, " " first " ") || index(KW, " " name " ") || first == "static" && nt == 2) name = ""
        else { kind = "func"; if (top) { fnum_top++; fnum_exp++; exp_name = name; exp_line = i } }
      } else if (match(line, /(^|[[:space:]])(final[[:space:]]+)?bool[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*[=;]/)) {
        s = substr(line, RSTART, RLENGTH); sub(/[[:space:]]*[=;]$/, "", s); sub(/^.*[[:space:]]/, "", s); name = s; kind = "bool"
      } else if (match(line, /^[[:space:]]*(static[[:space:]]+)?(const|final)[[:space:]]+([A-Za-z_][A-Za-z0-9_<>?]*[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=/)) {
        s = substr(line, RSTART, RLENGTH); sub(/[[:space:]]*=$/, "", s); sub(/^.*[[:space:]]/, "", s); name = s; kind = "var"
        if (line ~ /const/ && name ~ /^[A-Z][A-Z0-9_]+$/) emit(i, "constant-case", "warning", "Dart constant \"" name "\" should be lowerCamelCase (maxRetries)")
      } else if (match(line, /^[[:space:]]*var[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=/)) {
        s = substr(line, RSTART, RLENGTH); sub(/[[:space:]]*=$/, "", s); sub(/^.*[[:space:]]/, "", s); name = s; kind = "var"
      }
    }
    if (name == "") continue
    if (kind == "nested") { check_words(i, name, "function"); continue }
    check_words(i, name, (kind == "func") ? "function" : (kind == "type") ? "type" : "variable")
    if (kind == "func") {
      check_verb(i, name)
      if (LANG == "py") check_py_docs(i, name); else if (top || LANG != "ts") check_docs(i, name)
    }
    if (kind == "bool") check_bool(i, name)
  }
  if (!skipname && fnum_exp > 1) emit(exp_line, "one-function-per-file", "warning", fnum_exp " exported functions in one file; keep one per file")
  if (!skipname && LANG != "cs" && fnum_exp == 1 && fnum_cls == 0 && fnum_top == 1) {
    want = join_words(exp_name, (LANG == "ts") ? "-" : "_")
    if (want != stem) emit(exp_line, "file-name-matches", "warning", "file \"" stem "\" should be named after its function (" want ")")
  }
}
AWK_END

is_source() {
  case "$1" in
    *.min.js|*.g.cs|*.g.dart|*.freezed.dart|*.d.ts) return 1 ;;
    */node_modules/*|*/dist/*|*/build/*|*/vendor/*|*/bin/*|*/obj/*|*/.git/*) return 1 ;;
    *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.py|*.cs|*.dart) return 0 ;;
    *) return 1 ;;
  esac
}

# Added or changed line ranges for one tracked file, as "a-b,c-d" (empty if none).
changed_ranges() {
  git diff -U0 "$base" -- "$1" 2>/dev/null | awk '
    /^@@/ { s=$3; sub(/^\+/,"",s); n=split(s,p,","); st=p[1]; ln=(n>1)?p[2]:1
            if (ln>0) printf "%s%d-%d", (o++?",":""), st, st+ln-1 }'
}

files=()
file_ranges=()
if [[ ${#paths[@]} -gt 0 ]]; then
  for p in "${paths[@]}"; do
    if [[ -d "$p" ]]; then
      while IFS= read -r f; do files+=("$f"); file_ranges+=("all"); done < <(find "$p" -type f \
        -not -path '*/node_modules/*' -not -path '*/dist/*' -not -path '*/build/*' -not -path '*/.git/*' \
        -not -path '*/vendor/*' -not -path '*/bin/*' -not -path '*/obj/*' | sort)
    elif [[ -f "$p" ]]; then
      files+=("$p"); file_ranges+=("all")
    else
      echo "Not found: $p" >&2; exit 64
    fi
  done
else
  git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repository; pass paths." >&2; exit 64; }
  while IFS= read -r f; do
    [[ -n "$f" ]] || continue
    files+=("$f"); file_ranges+=("$(changed_ranges "$f")")
  done < <(git diff --name-only --diff-filter=AMR "$base" 2>/dev/null || true)
  while IFS= read -r f; do
    [[ -n "$f" ]] || continue
    files+=("$f"); file_ranges+=("all")
  done < <(git ls-files --others --exclude-standard)
fi

[[ ${#files[@]} -gt 0 ]] || { echo "check-names: no files to check" >&2; exit 0; }
errors=0
warnings=0
for idx in "${!files[@]}"; do
  file="${files[$idx]}"; range="${file_ranges[$idx]}"
  is_source "$file" || continue
  [[ -f "$file" ]] || continue
  [[ -n "$range" ]] || continue
  out="$(awk -v FILE="$file" -v RANGES="$range" -v VERBS="$verbs" -v STRICT="$strict" "$AWK_PROGRAM" "$file")"
  [[ -n "$out" ]] || continue
  printf '%s\n' "$out"
  errors=$((errors + $(printf '%s\n' "$out" | grep -c ': error: ' || true)))
  warnings=$((warnings + $(printf '%s\n' "$out" | grep -c ': warning: ' || true)))
done

echo "check-names: $errors error(s), $warnings warning(s)" >&2
[[ $errors -eq 0 ]]
