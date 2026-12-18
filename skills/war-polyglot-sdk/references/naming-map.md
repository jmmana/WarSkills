# Naming map

Each binding uses its language's native conventions. The mapping is mechanical, so use `scripts/name-map.sh` rather than guessing.

| Thing | Python | TypeScript | C# | Dart |
|---|---|---|---|---|
| Function | `validate_tax_id` | `validateTaxId` | `ValidateTaxId` | `validateTaxId` |
| Type | `TaxIdResult` | `TaxIdResult` | `TaxIdResult` | `TaxIdResult` |
| Constant | `MAX_LENGTH` | `MAX_LENGTH` | `MaxLength` | `maxLength` |
| Enum type | `Country` | `Country` | `Country` | `Country` |
| Enum member | `MEXICO` | `Mexico` or `MEXICO` | `Mexico` | `mexico` |
| Private member | `_helper` | `#helper` or `private` | `_helper` | `_helper` |

## Files and packages

| | Convention |
|---|---|
| Python module | `snake_case.py`; package name in `snake_case` or `kebab-case` on PyPI |
| TypeScript file | `kebab-case.ts`; npm package lowercase kebab-case |
| C# file | one public type per file, file named after the type (`PascalCase.cs`); NuGet id `PascalCase` |
| Dart file | `snake_case.dart`; pub.dev package `snake_case` |

## Rules

- Pick one canonical word list per name (`validate`, `tax`, `id`); every language derives from it.
- Acronyms follow each language's guidance; the script treats a run of capitals as one word when splitting.
- Async variants: keep the same base name, add the language's idiom (`Async` suffix in C#, `Promise`/`async` in TypeScript, `async` functions in Python and Dart) only where the language needs it.
- Official guides: Python PEP 8, the TypeScript handbook, Microsoft C# naming guidelines, Effective Dart.
