---
name: war-readme
description: Writes and audits project READMEs to one clean standard: centered hero with a one-line tagline, a few real badges, a first screen that says what it is and how to install it, measured numbers only, deep content moved to docs, and an English/Spanish pair kept in sync. Use when creating or rewriting a README, preparing a repository for launch, adding a translation, or when the user asks to make a README cleaner or more professional.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Readme

One clean README standard: a reader knows what the project is and how to install it before they scroll.

## Rules

1. The first screen answers two questions: what is this, how do I install it. Install or quick start sits above the fold.
2. Order: hero (logo, name, one-line tagline, 2 to 3 lines of what and why) → language switch → at most 6 badges → quick start (install plus minimal usage) → short features or catalog table → docs links → contributing → security → license → credits.
3. Only real badges: CI status, version, license, downloads. No decorative or vanity badges.
4. A collection (skills, plugins, packages) lists its items in a table that links each item's own README.
5. No unproven adjectives ("blazing", "powerful", "revolutionary"). Say what it does.
6. Numbers only if measured, with a link to how they were measured. Illustrative numbers are labeled "illustrative".
7. Long content (architecture, full API, guides, FAQ) goes to `docs/`, linked from the README.
8. A translation covers everything except code and command output, has the same structure, and changes in the same PR as the English file. See [references/bilingual.md](references/bilingual.md).
9. Every relative link resolves. No TODO, FIXME or placeholder text ships.
10. Security contact is GitHub private vulnerability reporting, not a personal email.
11. Credits name the author with a link to their GitHub profile.

## Workflow

1. **Read the project.** Manifest, entry points, existing docs. Do not invent features.
2. **Start from the template.** Copy [assets/README.template.md](assets/README.template.md) and fill it with facts from the project.
3. **Order and trim.** Apply rule 2. Move anything long to `docs/` and link it.
4. **Install and usage must run.** Execute the quick start commands once; paste real output, never imagined output.
5. **Audit.** `scripts/check-readme.sh [README.md]` prints `file:line: rule: message`. Exit 0 clean, 1 findings.
6. **Translate** (when requested): follow the bilingual reference, then rerun the audit on the English file; it checks the pair.
7. **Commit the README, translation and docs together.**

## What the audit checks

- A hero or H1; at least one badge; an install or quick start heading; a usage heading.
- A license heading or link.
- Relative links resolve to existing files.
- No TODO, FIXME or lorem ipsum.
- With `README.<lang>.md` next to it: same heading count, same code block count, and a language switch link in both files.

It cannot judge tone or truth. Review adjectives and numbers by hand (rules 5 and 6).

## Checklist

- [ ] Tagline is one line; what/why is 2 to 3 lines.
- [ ] Install is visible without scrolling.
- [ ] 6 badges or fewer, all real.
- [ ] No unmeasured numbers or unproven adjectives.
- [ ] Long content lives in `docs/`.
- [ ] Translation synced; both files link to each other.
- [ ] `check-readme.sh` exits 0.

## Go deeper

- [references/readme-standard.md](references/readme-standard.md): section by section standard.
- [references/bilingual.md](references/bilingual.md): English/Spanish pair rules.
- [assets/README.template.md](assets/README.template.md): fill-in template.
- Worked example: [examples/before-after.md](examples/before-after.md).
