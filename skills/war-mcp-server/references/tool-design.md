# Tool design

## Names

`verb_object`, lowercase snake_case, matching `^[a-z][a-z0-9_]*$`. Use a known verb: get, list, search, read, find, fetch, query, count, describe, check, validate, create, add, update, set, delete, remove, write, send, run, start, stop, cancel, export, import, convert, generate. One tool per job: `get_order` and `list_orders`, not `orders`.

## Descriptions

20 to 1024 characters. Say what it does, what it returns, limits, and when not to use it. The model chooses tools from this text.

## Input schema

```json
{
  "type": "object",
  "properties": {
    "status": { "type": "string", "enum": ["open", "closed"] },
    "limit": { "type": "integer", "minimum": 1, "maximum": 100, "default": 20 }
  },
  "additionalProperties": false
}
```

- Enums for closed sets; `required` for what is needed.
- Flat, few parameters; avoid free-form blobs.
- Pagination by cursor or offset with a hard maximum.

## Outputs

Return compact, stable-ordered text or structured JSON. Include counts and a truncation note. Do not return more than the task needs.

## Annotations

Mark read-only and destructive tools with the protocol's tool annotations where your SDK supports them; they are hints, so enforce safety in code too.
