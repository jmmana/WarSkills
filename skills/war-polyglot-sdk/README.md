# war-polyglot-sdk

Keeps one library consistent across Python, TypeScript/Node, .NET and Dart: mapped names, shared JSON test vectors, one release, parallel docs.

## Install

```bash
scripts/install-skill.sh war-polyglot-sdk
```

## Usage

Ask to add, port or review a function across bindings, or run the scripts:

```bash
bash skills/war-polyglot-sdk/scripts/name-map.sh validate_tax_id
bash skills/war-polyglot-sdk/scripts/check-vectors.sh vectors.json
```

## Files

- `SKILL.md`: rules, workflow, drift review checklist
- `scripts/name-map.sh`: name in each language's convention
- `scripts/check-vectors.sh`: validates a shared vectors file
- `references/`: naming map, test vectors, release together
- `examples/add-a-function.md`: worked example
