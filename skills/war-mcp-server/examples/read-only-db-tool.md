# Example: a read-only database tool

## Tool

`list_orders`: returns up to 100 orders for a status, newest first. Enabled only when `list_orders` is in the allowlist.

```json
{
  "name": "list_orders",
  "description": "List orders filtered by status, newest first. Returns id, status, total and created date. Max 100 rows; read-only.",
  "inputSchema": {
    "type": "object",
    "properties": {
      "status": { "type": "string", "enum": ["open", "closed"] },
      "limit": { "type": "integer", "minimum": 1, "maximum": 100 }
    },
    "required": ["status"],
    "additionalProperties": false
  }
}
```

## Handler rules

- Connect with a read-only role from the environment; the connection string never appears in output.
- Parameterized query on a view that excludes personal columns; `ORDER BY created_at DESC, id DESC` for stable output; `LIMIT` from the validated input.
- Statement timeout of a few seconds.
- On failure, return `isError: true` with "database unavailable, try again" and log details to stderr.

## Check

```
$ bash scripts/check-tool-names.sh tools.json
$ echo $?
0
```

Then run `npx @modelcontextprotocol/inspector` and call the tool with `limit: 1000`. It must return an `isError: true` result about the limit.
