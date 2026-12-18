# Safe defaults

## Allowlist

Start with every tool disabled. Enable by name through config or an environment variable such as a comma-separated list. Unknown names in the list are a startup error, not silently ignored. Keep write tools behind a second switch so enabling reads never enables writes.

## Limits

- Timeout per call (for example 10 to 30 seconds); cancel the work, do not just stop waiting.
- Output cap in bytes or rows; when truncated, add a note and how to page.
- Input caps: `maxLength`, `maxItems`, numeric `minimum` and `maximum`.
- Concurrency cap per server.

## Secrets

- Read credentials from the environment or a secret store, never from tool arguments.
- Never echo configuration, headers or connection strings in results or errors.
- Redact known patterns (tokens, passwords, keys) before returning content that came from files, logs or databases.

## Transport

- stdio: stdout carries only protocol messages. Log to stderr.
- HTTP: authenticate every request, bind to localhost unless exposure is intended, and check the Origin header.

## Errors

Return `isError: true` with a one-line message the model can act on ("limit must be at most 100"). Do not leak stack traces or file paths.

## Data access

Use a read-only database role, parameterized queries and an allowlist of tables or views. Prefer views that already exclude sensitive columns.
