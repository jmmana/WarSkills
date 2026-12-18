#!/usr/bin/env bash
# Find existing functions whose names (or doc comments) overlap a "verb object" query.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: find-similar.sh "<verb object or name>" [path] [--top N]
       find-similar.sh --list [path]

Splits camelCase, snake_case and kebab-case into lowercase tokens, scans function
definitions in TypeScript/JavaScript, Python, C# and Dart files under path
(default .), and ranks them by token overlap with the query.

Output: file:line name score   (score is 0-100; name matches count fully,
doc-comment matches count half). Default --top is 10.

--list prints every function as tab-separated: file, line, name, one-line doc
(used by build-catalog.sh). Test files, generated files and node_modules, dist,
build, vendor, bin, obj and .git are skipped.

Exit codes: 0 matches found, 1 no match (create a new function), 64 usage error.
USAGE
}

top=10
list_mode=0
query=""
path="."
positional=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --top) [[ $# -ge 2 && "$2" =~ ^[0-9]+$ ]] || { usage >&2; exit 64; }; top="$2"; shift 2 ;;
    --list) list_mode=1; shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) positional+=("$1"); shift ;;
  esac
done
if [[ $list_mode -eq 1 ]]; then
  [[ ${#positional[@]} -le 1 ]] || { usage >&2; exit 64; }
  [[ ${#positional[@]} -eq 1 ]] && path="${positional[0]}"
else
  [[ ${#positional[@]} -ge 1 && ${#positional[@]} -le 2 ]] || { usage >&2; exit 64; }
  query="${positional[0]}"
  [[ ${#positional[@]} -eq 2 ]] && path="${positional[1]}"
fi
[[ -e "$path" ]] || { echo "Not found: $path" >&2; exit 64; }

read -r -d '' AWK_PROGRAM <<'AWK_END' || true
function trimmed(s) { sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]+$/, "", s); return s }
function ident_after(line, kw,   s) {
  if (match(line, "(^|[^A-Za-z0-9_$])" kw "[[:space:]*]+[A-Za-z_$][A-Za-z0-9_$]*")) {
    s = substr(line, RSTART, RLENGTH); sub(/^.*[[:space:]*]/, "", s); return s
  }
  return ""
}
function clean_doc(s) {
  gsub(/<\/?summary>/, "", s); sub(/^\/\*\*?/, "", s); sub(/\*\/.*$/, "", s)
  sub(/^\/\/\/?/, "", s); sub(/^#+/, "", s); sub(/^\*+/, "", s)
  return trimmed(s)
}
function doc_before(i,   j, t, d, k) {
  j = i - 1
  while (j >= 1 && (trimmed(L[j]) == "" || trimmed(L[j]) ~ /^(@[A-Za-z]|\[[A-Za-z])/)) j--
  if (j < 1) return ""
  t = trimmed(L[j])
  if (t ~ /^\/\/\//) { return clean_doc(t) }
  if (t ~ /\*\/$/) {
    k = j
    while (k >= 1 && L[k] !~ /\/\*/ && j - k < 12) k--
    for (d = k; d <= j; d++) { t = clean_doc(trimmed(L[d])); if (t != "") return t }
  }
  if (t ~ /^\/\//) return clean_doc(t)
  return ""
}
function doc_py(i,   j, t) {
  for (j = i + 1; j <= N && j <= i + 8; j++) {
    t = trimmed(L[j])
    if (t == "") continue
    if (t ~ /^[rRuU]?("""|''')/) { sub(/^[rRuU]?("""|''')/, "", t); sub(/("""|''').*$/, "", t); return trimmed(t) }
    return ""
  }
  return ""
}
function out(i, name, doc) {
  if (name == "" || name ~ /^__/) return
  gsub(/\t/, " ", doc)
  printf "%s\t%d\t%s\t%s\n", FILE, i, name, doc
}
BEGIN {
  KW = " if for while switch catch return else new await using lock foreach yield throw case do typeof get set "
  ext = FILE; sub(/^.*\./, "", ext)
  LANG = (ext == "py") ? "py" : (ext == "cs") ? "cs" : (ext == "dart") ? "dart" : "ts"
  N = 0
}
{ L[++N] = $0 }
END {
  inc = 0
  for (i = 1; i <= N; i++) {
    line = L[i]; t = trimmed(line)
    if (LANG != "py") {
      if (inc) { if (t ~ /\*\//) inc = 0; continue }
      if (t ~ /^\/\*/ && t !~ /\*\//) { inc = 1; continue }
    }
    name = ""
    if (LANG == "ts") {
      if (line ~ /(^|[[:space:]])function[[:space:]*]+[A-Za-z_$]/) name = ident_after(line, "function")
      else if (match(line, /^[[:space:]]*(export[[:space:]]+)?(const|let|var)[[:space:]]+[A-Za-z_$][A-Za-z0-9_$]*/)) {
        s = substr(line, RSTART, RLENGTH); sub(/^.*[[:space:]]/, "", s)
        rhs = line; sub(/^[^=]*=[[:space:]]*/, "", rhs)
        if (line ~ /=>/ || rhs ~ /^(async[[:space:]]+)?function/) name = s
      }
      if (name != "") out(i, name, doc_before(i))
    } else if (LANG == "py") {
      if (line ~ /^[[:space:]]*(async[[:space:]]+)?def[[:space:]]+[A-Za-z_]/) out(i, ident_after(line, "def"), doc_py(i))
    } else if (LANG == "cs") {
      if (line ~ /^[[:space:]]*(public|private|protected|internal|static)/ && line ~ /\(/ && line !~ /(=|[[:space:]]new[[:space:]])/) {
        pre = line; sub(/\(.*$/, "", pre); sub(/[[:space:]]+$/, "", pre)
        nt = split(pre, tok, /[[:space:]]+/); cnt = 0; last = ""
        for (k = 1; k <= nt; k++) {
          if (tok[k] == "" || index(" public private protected internal static async override virtual sealed abstract readonly extern unsafe new partial ", " " tok[k] " ")) continue
          cnt++; last = tok[k]
        }
        if (cnt >= 2) out(i, last, doc_before(i))
      }
    } else if (LANG == "dart") {
      if (match(line, /^[[:space:]]*(static[[:space:]]+)?[A-Za-z_][A-Za-z0-9_<>?, ]*[[:space:]]+[a-z_][A-Za-z0-9_]*[[:space:]]*\(/) && (line ~ /\{[[:space:]]*$/ || line ~ /=>/)) {
        pre = substr(line, RSTART, RLENGTH); sub(/\([[:space:]]*$/, "", pre); sub(/[[:space:]]+$/, "", pre)
        nt = split(pre, tok, /[[:space:]]+/); name = tok[nt]; first = tok[nt - 1]
        if (!index(KW, " " first " ") && !index(KW, " " name " ")) out(i, name, doc_before(i))
      }
    }
  }
}
AWK_END

list_functions() {
  local file
  find "$path" -type f \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' -o -name '*.mjs' \
      -o -name '*.py' -o -name '*.cs' -o -name '*.dart' \) \
    -not -path '*/node_modules/*' -not -path '*/dist/*' -not -path '*/build/*' -not -path '*/.git/*' \
    -not -path '*/vendor/*' -not -path '*/bin/*' -not -path '*/obj/*' \
    -not -name '*.min.js' -not -name '*.d.ts' -not -name '*.g.cs' -not -name '*.g.dart' -not -name '*.freezed.dart' \
    -not -name '*.test.*' -not -name '*.spec.*' -not -name 'test_*.py' -not -name '*_test.py' \
    -not -name '*_test.dart' -not -name '*Tests.cs' -not -name '*Test.cs' -not -path '*/__tests__/*' | sort |
  while IFS= read -r file; do
    awk -v FILE="$file" "$AWK_PROGRAM" "$file"
  done
}

if [[ $list_mode -eq 1 ]]; then
  list_functions
  exit 0
fi

tokenize() {
  printf '%s' "$1" | awk '{
    s = $0; out = ""
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1); p = (i > 1) ? substr(s, i - 1, 1) : ""; nx = substr(s, i + 1, 1)
      if (c ~ /[^A-Za-z0-9]/) { out = out " "; continue }
      if (c ~ /[A-Z]/ && (p ~ /[a-z0-9]/ || (p ~ /[A-Z]/ && nx ~ /[a-z]/))) out = out " "
      out = out tolower(c)
    }
    print out }'
}

query_tokens="$(tokenize "$query")"
[[ -n "${query_tokens// /}" ]] || { echo "Empty query" >&2; exit 64; }

results="$(list_functions | while IFS=$'\t' read -r file line name doc; do
  printf '%s\t%s\t%s\t%s\t%s\n' "$file" "$line" "$name" "$(tokenize "$name")" "$(tokenize "$doc")"
done | awk -F'\t' -v Q="$query_tokens" '
  BEGIN { nq = split(Q, qt, " "); for (i = 1; i <= nq; i++) qset[qt[i]] = 1 }
  {
    nn = split($4, nt, " "); nd = split($5, dt, " ")
    delete seen; hit = 0; dochit = 0
    for (i = 1; i <= nn; i++) if ((nt[i] in qset) && !(nt[i] in seen)) { seen[nt[i]] = 1; hit++ }
    for (i = 1; i <= nd; i++) if ((dt[i] in qset) && !(dt[i] in seen)) { seen[dt[i]] = 1; dochit++ }
    score = int(100 * (hit + 0.5 * dochit) / nq + 0.5); if (score > 100) score = 100
    if (hit + dochit > 0) printf "%03d\t%s:%s\t%s\t%d\n", score, $1, $2, $3, score
  }' | sort -t$'\t' -k1,1nr -k3,3 | head -n "$top")"

if [[ -z "$results" ]]; then
  echo "No similar function found for: $query" >&2
  exit 1
fi
printf '%s\n' "$results" | awk -F'\t' '{ printf "%s %s %d\n", $2, $3, $4 }'
