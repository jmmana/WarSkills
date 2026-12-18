# CI gate

## budgets.json

```json
{
  "reference": "last release v1.4.0",
  "css": "excluded",
  "margin_percent": 5,
  "entries": {
    "src/index.ts": { "reference_bytes": 14200 }
  }
}
```

Keep it committed. Changing a number needs a reviewed reason in the PR.

## Workflow step

```yaml
- name: Size budget
  run: |
    bash skills/war-size-budget/scripts/measure-size.sh \
      --entry src/index.ts --reference 14200 --margin 5
```

The step fails on exit code 1 (over budget). Exit 64 means a usage error such as a missing file.

For several entries, loop over them in a small shell script that reads `budgets.json` and runs the command once per entry; fail if any run exits non-zero. Pin the Node version so the esbuild result is stable, and pin the esbuild version if you need identical bytes between runs.
