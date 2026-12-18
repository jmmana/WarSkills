# Shared test vectors

One JSON file, loaded by every binding's test suite. If a case is not in the file, it is not part of the contract.

## Format

A top-level array. Each item has a unique `name`, an `input`, and exactly one of `expected` (success) or `error` (an error code):

```json
[
  {"name": "valid_tax_id", "input": "ABCD800101XYZ", "expected": true},
  {"name": "empty_is_invalid", "input": "", "error": "INVALID_TAX_ID"}
]
```

Validate with `bash scripts/check-vectors.sh vectors.json`. Keep the file in one place (for example `spec/vectors/`) and let each binding read it by relative path; do not copy it per language.

## Loading it

- **Python (pytest):** load with `json.load`, then `@pytest.mark.parametrize("case", cases, ids=[c["name"] for c in cases])`.
- **TypeScript (Vitest or Jest):** `it.each(cases)("$name", (c) => { ... })`.
- **C# (xUnit):** a `MemberData` property that yields each case; the test asserts the result or the exception code.
- **Dart (`package:test`):** a `for` loop over the decoded list that calls `test(c['name'], () { ... })`.

For `error` cases, assert the language's exception carries the same error code, not the same message.

## Good cases

Happy path, boundaries, empty and null, Unicode, large input, and one case per error code.
