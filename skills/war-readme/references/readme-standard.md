# README standard

## Order

1. **Hero**: logo (optional), project name as H1, one-line tagline, then 2 to 3 lines on what it is and why it exists. Center it with an HTML block if you like; keep it short.
2. **Language switch**: one line, for example `English | Espanol`, linking both files.
3. **Badges**: at most 6, all real (CI, version, license, downloads). Link each to the page it reports on.
4. **Quick start**: install command and the smallest working usage. Must fit on the first screen.
5. **Features or catalog**: a short list, or a table when the project is a collection (one row per item, linking the item's own README).
6. **Docs**: links into `docs/`.
7. **Contributing**: link to CONTRIBUTING and the Code of Conduct.
8. **Security**: link to SECURITY; reports go through GitHub private vulnerability reporting.
9. **License**: name and link.
10. **Credits**: author name linked to their profile.

## Writing rules

- Say what the thing does. Drop unproven adjectives.
- A number needs a measurement and a link to how it was measured. Otherwise remove it or label it "illustrative".
- Commands in code blocks, copy-pasteable, tested once.
- Prefer a table over a long bullet list when items share attributes.
- Anything longer than a screen on one topic moves to `docs/<topic>.md`.
- Headings are stable; other files link to them.

## Language notes

Keep examples in the language of the project (TypeScript/JavaScript, Python, C#, Dart): show the real install command (`npm install`, `pip install`, `dotnet add package`, `dart pub add` or `flutter pub add`).

## Anti-patterns

- A wall of badges.
- A table of contents above the install instructions.
- Screenshots with no caption and no alt text.
- "Coming soon" sections.
- Feature lists copied from a marketing page.
