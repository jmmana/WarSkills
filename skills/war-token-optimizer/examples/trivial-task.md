# Example: trivial task

## Request

> Fix the typo "recieve" in README.md

## Classification

```
$ scripts/classify-task.sh "Fix the typo 'recieve' in README.md"
haiku  reason: search, read, check or mechanical work
```

## Plan

One known file, one known word. Rule 3: do it directly in the main thread. A subagent would cost a brief plus its own context for a one-line edit.

If it were a batch ("fix 'recieve' everywhere in the repo"), launch one Haiku subagent:

```
model: haiku
Goal: replace "recieve" with "receive" in all tracked text files.
Scope: docs and source text only; skip lockfiles and vendored code.
Token rules: grep for matches, edit only matching lines, no whole-file reads.
Report: at most 10 lines: files changed, count of replacements, anything skipped.
```

## What comes back

```
Replaced 7 occurrences in 4 files (README.md, docs/usage.md, src/mail.ts, src/mail.test.ts).
Skipped: package-lock.json (generated).
Open issues: none.
```

## Why it saves tokens

The single edit never leaves the main thread. The batch case runs on the cheapest tier and returns 3 lines, so the main context never sees the grep output.
