# Per-language table

| Item | TypeScript / JavaScript | Python | C# | Dart |
|---|---|---|---|---|
| File | `format-date.ts` (kebab-case) | `format_date.py` (snake_case) | `DateFormatter.cs` (type name) | `format_date.dart` (snake_case) |
| Function | `formatDate` | `format_date` | `FormatDate` | `formatDate` |
| Type or class | `DateFormatter` | `DateFormatter` | `DateFormatter` | `DateFormatter` |
| Variable | `userName` | `user_name` | `userName` | `userName` |
| Boolean | `isReady`, `hasItems` | `is_ready`, `has_items` | `IsReady` (property), `isReady` (local) | `isReady`, `hasItems` |
| Constant | `MAX_RETRIES` | `MAX_RETRIES` | `MaxRetries` | `maxRetries` |
| Private | `#cache` | `_cache` | `_cache` | `_cache` |
| Doc comment | `/** Formats a date. */` | `"""Format a date."""` | `/// <summary>Formats a date.</summary>` | `/// Formats a date.` |
| Tests | `format-date.test.ts` | `test_format_date.py` | `DateFormatterTests.cs` | `format_date_test.dart` |

Notes:

- Python: the standard style guide is PEP 8 (https://peps.python.org/pep-0008/).
- C#: see the .NET naming guidelines (https://learn.microsoft.com/dotnet/standard/design-guidelines/naming-guidelines).
- Dart: see Effective Dart, Style (https://dart.dev/effective-dart/style).
- TS/JS: `#field` is a real private field in the language, not only a convention.
- C# keeps one public type per file; small private helper types may share a file.
- Test file suffixes (`.test`, `.spec`) are stripped before the file name is checked.
