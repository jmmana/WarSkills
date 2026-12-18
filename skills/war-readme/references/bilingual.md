# English/Spanish pair

Files: `README.md` (English, the source) and `README.es.md` (Spanish). Other languages follow the same pattern: `README.<lang>.md`.

## Rules

- Same structure: same headings in the same order, same number of code blocks.
- Translate everything except code and command output. Translate comments inside code blocks only if they are prose for the reader.
- Keep file names, commands, flags, identifiers and URLs unchanged.
- A language switch line in both files, near the top, linking to the other file.
- Same PR: when the English README changes, update the translation in that PR. Never leave the pair out of sync.
- Links to `docs/` pages point to the translated page if it exists, otherwise to the English one.

## Workflow

1. Finish the English README first.
2. Translate section by section, keeping the heading count.
3. Run `scripts/check-readme.sh README.md`: it compares heading and code block counts and checks both switch links.
4. Read both once for meaning, not word-for-word.

## Tone

Natural, neutral Spanish; avoid literal calques ("correr" for "run" is fine, "performar" is not). Keep technical terms people actually use in English (commit, pull request, token) in English.
