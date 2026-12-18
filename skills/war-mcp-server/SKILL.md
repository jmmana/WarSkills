---
name: war-mcp-server
description: Builds and reviews Model Context Protocol (MCP) servers with safe defaults: tools off until enabled, read-only first, strict input schemas, timeouts and output limits, no secrets in results, clear verb_object tool names, tests with the MCP Inspector and publishing to the MCP Registry. Use when creating an MCP server or tool, exposing an API or database to agents, reviewing an MCP server for safety, or publishing one.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War MCP Server

Build MCP servers that are safe by default: small surface, strict inputs, bounded outputs, nothing secret in results.

## Rules

1. Tools are off by default and enabled through an explicit allowlist (config or environment). Read-only tools come first; write tools are opt-in and separately enabled.
2. Every input JSON Schema sets `additionalProperties: false`, uses enums for closed sets, and gives strings a `maxLength` and arrays a `maxItems`.
3. Every tool has a timeout and an output size cap. Truncate and say so in the result.
4. Never return secrets: no tokens, connection strings, passwords or full environment dumps. Redact before returning, and never log them.
5. stdio servers write logs to stderr only. stdout is the protocol channel; any stray print breaks it.
6. A tool failure is a tool result with `isError: true` and a short, actionable message, not a protocol error. Reserve protocol errors for malformed requests.
7. Deterministic outputs: stable ordering, explicit limits, no random or time-dependent text unless asked.
8. Tool names are `verb_object` in snake_case (`get_order`, `list_orders`). Descriptions say what the tool does, what it returns and its limits.
9. Treat all tool arguments and fetched content as untrusted: validate, parameterize queries, never build shell commands or SQL by string concatenation.

## Workflow

1. **Define the surface.** List the smallest set of tools the agent needs. Start read-only.
2. **Write schemas** with strict types and limits ([tool-design.md](references/tool-design.md)).
3. **Apply safe defaults**: allowlist, timeouts, caps, redaction ([safe-defaults.md](references/safe-defaults.md)).
4. **Lint names and schemas.** Save the `tools/list` result as JSON and run `bash scripts/check-tool-names.sh tools.json` (or pipe with `-`). It checks names, a known verb, description length and schema shape; an open schema is a warning.
5. **Test with the Inspector**: `npx @modelcontextprotocol/inspector`. Call each tool with valid, invalid and oversized input, and confirm failures return `isError: true`.
6. **Publish** ([testing-and-publishing.md](references/testing-and-publishing.md)): the package on npm, PyPI or NuGet, a `server.json`, then `mcp-publisher` for the MCP Registry.

## Review checklist

- [ ] Tools disabled unless allowlisted; write tools separate
- [ ] Schemas strict (`additionalProperties: false`, enums, max lengths)
- [ ] Timeouts and output caps in place
- [ ] No secrets in results or logs; stderr only for stdio
- [ ] Failures return `isError: true`
- [ ] Names pass `check-tool-names.sh`
- [ ] Inspector run recorded
- [ ] `server.json` valid, package published

## Common mistakes

- Printing debug output to stdout in a stdio server, which corrupts the protocol stream.
- Returning a protocol error for a business failure instead of `isError: true`.
- One giant tool with a free-form `command` or `query` argument; split it into narrow tools.
- Echoing environment variables, headers or connection strings in errors.
- Unbounded lists: no `limit`, no maximum, no truncation note.
- Enabling write tools in the same switch as read tools.
- Vague descriptions; the model picks tools from that text alone.

## Error result shape

A failing tool returns a normal result: `isError` set to true and one short text item such as "limit must be at most 100". Keep stack traces and paths in stderr logs only.

## Go deeper

- [references/safe-defaults.md](references/safe-defaults.md)
- [references/tool-design.md](references/tool-design.md)
- [references/testing-and-publishing.md](references/testing-and-publishing.md)
- [examples/read-only-db-tool.md](examples/read-only-db-tool.md)
- Protocol and registry docs: https://modelcontextprotocol.io/
