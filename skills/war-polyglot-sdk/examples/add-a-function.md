# Example: add validate_tax_id

## 1. Names

```
$ bash scripts/name-map.sh validate_tax_id
python:     validate_tax_id
typescript: validateTaxId
csharp:     ValidateTaxId
dart:       validateTaxId
type:       ValidateTaxId
```

## 2. Spec

`validate_tax_id(value: string) -> bool`. Empty input fails with error code `INVALID_TAX_ID`.

## 3. Vectors (`spec/vectors/validate_tax_id.json`)

```json
[
  {"name": "valid_tax_id", "input": "ABCD800101XYZ", "expected": true},
  {"name": "empty_is_invalid", "input": "", "error": "INVALID_TAX_ID"}
]
```

`bash scripts/check-vectors.sh spec/vectors/validate_tax_id.json` exits 0.

## 4. Bindings

```python
def validate_tax_id(value: str) -> bool: ...
```

```ts
export function validateTaxId(value: string): boolean { /* ... */ }
```

```csharp
public static bool ValidateTaxId(string value) { /* ... */ }
```

```dart
bool validateTaxId(String value) { /* ... */ }
```

Each suite loads the same JSON and asserts `expected`, or that the exception carries `INVALID_TAX_ID`.

## 5. Docs and release

Add the same call to the docs in all four languages, then release all bindings under one version.
