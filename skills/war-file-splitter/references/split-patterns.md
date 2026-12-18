# Split patterns per language

In every pattern the original path keeps working: callers import from the same place and get the same names.

## TypeScript / JavaScript

Before: `utils.ts` exports `formatDate`, `parseConfig`, `slugify`.

After:

```
utils.ts            (re-exports only)
format-date.ts
parse-config.ts
slugify.ts
```

```ts
// utils.ts
export { formatDate } from './format-date';
export { parseConfig } from './parse-config';
export { slugify } from './slugify';
```

- Keep `export type` for types when the project uses `isolatedModules` or `verbatimModuleSyntax`: `export type { Options } from './options';`.
- A folder can be the module: `utils/index.ts` re-exports the files, and `import ... from './utils'` still resolves.
- Beware circular imports between the new files; move shared types to their own file.
- Barrel files can slow bundlers and tests in large projects; keep the original as a thin re-export and let new code import the specific file.

## Python

Before: `helpers.py`. After: a package.

```
helpers/__init__.py   (re-exports)
helpers/format_date.py
helpers/parse_config.py
```

```python
# helpers/__init__.py
from .format_date import format_date
from .parse_config import parse_config

__all__ = ["format_date", "parse_config"]
```

- Delete `helpers.py` in the same commit that creates the package; a module and a package with the same name conflict.
- Watch for circular imports; import inside the function only as a last resort and say why in a comment.
- `mock.patch("helpers.format_date")` targets in tests may need the new module path.

## C#

- One public type per file, file named after the type. Moving a type to its own file does not change its namespace, so callers are unaffected.
- To split one large class across files without changing it, use `partial class` in each file (same namespace, same name, same accessibility). It is a staging step: split by responsibility into separate types later.
- Namespaces follow folders by convention; if you move files to new folders, keep the namespace unchanged for the public API.

## Dart

```dart
// utils.dart
export 'format_date.dart';
export 'parse_config.dart';
```

- Use `export` to keep the old import path working; `hide` and `show` can limit what is exposed.
- Code in `lib/src/` is private to the package by convention; export what is public from the top-level library file.
- Private names (leading underscore) are private to the library (file); a private helper used by two new files must become public or move with its users.

## Official docs

- TypeScript modules: https://www.typescriptlang.org/docs/handbook/modules/introduction.html
- Python packages: https://docs.python.org/3/tutorial/modules.html#packages
- C# partial classes: https://learn.microsoft.com/dotnet/csharp/programming-guide/classes-and-structs/partial-classes-and-methods
- Dart libraries: https://dart.dev/language/libraries
