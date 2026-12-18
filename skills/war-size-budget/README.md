# war-size-budget

Measures first-load size (minified ESM, gzip -9) of a web library or app and enforces a budget against a reference or your last release.

## Install

```bash
scripts/install-skill.sh war-size-budget
```

## Usage

Ask for a size check, or run the script directly:

```bash
bash skills/war-size-budget/scripts/measure-size.sh --file dist/index.js --budget 15000
```

## Files

- `SKILL.md`: rules, workflow, checklist
- `scripts/measure-size.sh`: `--entry` (esbuild) or `--file`, `--budget`, `--reference`, `--margin`, `--json`
- `references/`: methodology, reducing size, CI gate
- `examples/over-budget.md`: a failing check, fixed
