# Testing and publishing

## Test

1. Unit-test each tool handler with valid, invalid and oversized input.
2. Run the Inspector: `npx @modelcontextprotocol/inspector`, connect to your server, list tools, call each one.
3. Save the `tools/list` result and run `scripts/check-tool-names.sh` on it.
4. Check that a failing call returns `isError: true` and that stdout holds only protocol messages.
5. With the allowlist empty, confirm no tool is listed or callable.

## Publish

1. Publish the package to its registry: npm, PyPI or NuGet.
2. Write a `server.json` describing the server and pointing at the package. Follow the current schema in the MCP Registry docs; do not guess fields.
3. Publish it with `mcp-publisher` (log in, then publish). Authentication proves you own the namespace.
4. Re-install from the registry in a clean environment and run the Inspector once more.

Version the package and `server.json` together; bump both on each release.

Docs: https://modelcontextprotocol.io/ and the MCP Registry repository linked from it.
