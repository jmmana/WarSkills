---
name: war-public-ready
description: Checks a repository before it goes public or before each release: secrets and tokens, personal emails, absolute home-folder paths, private names from a deny list, and missing LICENSE, README or SECURITY files. Use before making a repository public, before publishing a package, before pushing to an open-source repository, or when the user asks whether something is safe to publish.
license: Apache-2.0
metadata:
  version: "0.1.0"
  author: Juan Manuel Castillo Pinto
---

# War Public Ready

Find what must not leave the building before a repository goes public or a release ships. Scan first, fix, rescan, then publish.

## Rules

1. Scan before every first publication and before every release, not once.
2. A leaked secret is compromised. Rotate or revoke it first. Removing it from history is not enough: forks, clones and caches may already hold it.
3. Never paste a real secret into chat, an issue, a commit message or a test. Build secret-like test strings at runtime by concatenation.
4. Never mask a finding by editing the scanner. Fix the file, or add a justified allow entry.
5. Allow entries are narrow: one line marker or one precise regex, with a reason.
6. Scan the whole history, not only the working tree, before going public (see the checklist).
7. Missing LICENSE, README or SECURITY files are warnings the owner must resolve before launch.
8. Security reports go through GitHub private vulnerability reporting, never through a personal email.

## What the scan flags

| Rule | Looks for |
|---|---|
| private-key | PEM private key headers |
| aws-key-id | AWS access key ids |
| github-token | GitHub token prefixes (`gh` plus `p`, `o`, `u`, `s` or `r`, then `_`) |
| slack-token | Slack tokens |
| api-key | `sk-` style API keys |
| generic-secret | `api_key`, `secret`, `token`, `password` assigned a quoted value of 8+ characters |
| email | Emails, except noreply addresses, `example.com`, `example.org`, `users.noreply.github.com` |
| home-path | Absolute home folders on macOS, Linux and Windows |
| deny-list | Words from `.public-deny` (see [references/deny-list.md](references/deny-list.md)) |

Matches are masked in the output (first four characters and a length), so the report itself is safe to share.

## Workflow

1. **Scan.** Run `scripts/scan-public.sh [--deny-file FILE] [--allow-file FILE] [path]`. It reads git-tracked files, or every file when the path is not a git repo. Output is `file:line: rule: masked-match`. Exit 0 clean, 1 findings.
2. **Triage each finding.** Real secret: rotate first, then remove. Personal data: replace with a placeholder or a noreply address. False positive: add `public-ready: allow` on that line (a comment in the file's language), or an entry in `.public-allow`.
3. **Check the history.** Follow [references/checklist.md](references/checklist.md): scan past commits, not just HEAD.
4. **Check the files.** LICENSE, README and SECURITY must exist and be correct for the project.
5. **Rescan until exit 0**, then publish.

## Allow and deny files

- `.public-deny`: one word per line, case-insensitive, `#` comments. Put private project names, client names, internal hostnames and codenames here. Keep the file itself out of the public repo if its words are private (it is skipped by the scan).
- `.public-allow`: one extended regex per line, matched against the flagged text. Use sparingly.

## Checklist

- [ ] Scan exits 0 on the working tree.
- [ ] History scanned; any past secret rotated.
- [ ] Deny list reviewed and applied.
- [ ] LICENSE, README, SECURITY present.
- [ ] No absolute local paths or personal emails in docs, configs, tests or lockfiles.
- [ ] CI secrets stay in the secret store, never in the repo.

## Go deeper

- [references/checklist.md](references/checklist.md): the go-public checklist, history scanning, rotation.
- [references/deny-list.md](references/deny-list.md): building and maintaining the deny list.
- Worked example: [examples/going-public.md](examples/going-public.md).
