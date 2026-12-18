# Example: implementation task

## Request

> Add pagination to the /users endpoint with tests

## Classification

```
$ scripts/classify-task.sh "Add pagination to the /users endpoint with tests"
sonnet  reason: implementation work (default tier)
```

## Plan

| Step | Model | Job |
|---|---|---|
| 1 | Haiku | Scout: find the endpoint, its tests and existing pagination helpers |
| 2 | Sonnet | Implement pagination and add tests using the scout's file list |
| 3 | Haiku | Run only the affected tests and summarize failures |

Step 1 brief (excerpt):

```
model: haiku
Goal: locate the /users route handler, its tests, and any existing pagination helper.
Token rules: grep first, read line ranges only.
Report: at most 12 lines: file paths with one-line purpose, helpers worth reusing.
```

## What comes back

```
Handler: src/routes/users.ts (GET /users, lines 20-55, returns all rows)
Tests: tests/users.test.ts
Helper: src/lib/paginate.ts (used by /orders, reusable)
Open issues: none
```

Step 3 report:

```
Ran tests/users.test.ts: 9 passed, 1 failed.
Failure: "page 2 returns next items" expects 10 rows, got 11 (off by one in offset).
```

Sonnet fixes the offset; Haiku re-runs.

## Why it saves tokens

Exploration and test output stay in Haiku's context. Sonnet receives a short file list instead of reading the repo, and the main thread keeps three small reports.
