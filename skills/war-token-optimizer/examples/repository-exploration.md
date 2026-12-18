# Example: repository exploration

## Request

> How does authentication work in this repo?

## Classification

```
$ scripts/classify-task.sh "How does authentication work in this repo?"
sonnet  reason: implementation work (default tier)
```

The keyword hint finds no signal here and falls back to the default. Judgment overrides it: this is read-only exploration, which belongs to Haiku. This is why the script is a hint, not an authority.

## Plan

Launch one or two Haiku explore subagents with disjoint scopes (for example "login and session creation" and "middleware and token checks"). The main thread does not read the 40 files itself.

```
model: haiku
Goal: explain how login and session creation work.
Scope: auth-related files only.
Token rules: grep for "auth", "login", "session", "token"; read line ranges.
Report: at most 15 lines: flow in order, files with line ranges, open questions.
```

## What comes back

```
Flow: POST /login (src/auth/login.ts:12-48) -> verifies password (src/auth/hash.ts:5)
 -> creates session (src/auth/session.ts:20-41) -> sets cookie.
Middleware: src/middleware/require-auth.ts:8-30 reads the cookie, loads the session.
Tokens: sessions expire after a configured TTL (src/config.ts:14).
Open questions: refresh flow not found.
```

## Why it saves tokens

The files are read once, in a disposable context, and the main thread keeps a 7-line map. Follow-up questions can use the line ranges directly.
