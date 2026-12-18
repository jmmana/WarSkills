# war-mcp-server

Builds and reviews MCP servers with safe defaults: default-off tools, read-only first, strict schemas, timeouts, output caps, no secrets, Inspector tests and registry publishing.

## Install

```bash
scripts/install-skill.sh war-mcp-server
```

## Usage

Ask to create, review or publish an MCP server, or lint a `tools/list` result:

```bash
bash skills/war-mcp-server/scripts/check-tool-names.sh tools.json
```

## Files

- `SKILL.md`: rules, workflow, review checklist
- `scripts/check-tool-names.sh`: lints tool names, descriptions and schemas
- `references/`: safe defaults, tool design, testing and publishing
- `examples/read-only-db-tool.md`: a read-only database tool
