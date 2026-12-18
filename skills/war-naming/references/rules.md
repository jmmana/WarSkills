# Naming rules and reasons

| Rule | Reason |
|---|---|
| One exported function per file, file named after it | A name search finds the file, and diffs touch one thing |
| Function = approved verb + object | The verb tells the effect, the object tells the target; no need to open the body |
| Avoid `do`, `process`, `manage`, bare `handle` | They fit any function, so they tell the reader nothing |
| Full words, short allowlist of abbreviations | Readers should not decode `cfg` or `cnt`; the allowlist holds terms everyone knows |
| Booleans as is/has/can/should | `if (isReady)` reads as a sentence; `if (ready)` could be a value or a flag |
| Constants follow the language | Tools and readers in each ecosystem expect their own style |
| Private members marked by the language idiom | Visibility is visible at the call site |
| Feature files named after their option | The option name leads straight to the file that implements it |
| One-line doc comment per function | Hover help and generated docs work without opening the code |
| Public names never change | Callers outside the repo cannot be updated by you |
| Check new and changed code only | Legacy code never blocks a change, and renames stay reviewable |

## Where to be flexible

- A project convention that is already stricter wins; match it.
- Framework-mandated names (for example route files, test files, `index`, `__init__`) stay as the framework requires. The script skips `index`, `main`, `setup`, `conftest` and `__init__`.
- Component files in React (`Button.tsx`) conflict with kebab-case file names. Follow the project's existing rule and say so in the review.
