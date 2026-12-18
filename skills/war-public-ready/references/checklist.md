# Go-public checklist

## 1. Working tree

Run `scripts/scan-public.sh .` until it exits 0. Review warnings for missing LICENSE, README and SECURITY files.

## 2. History

A clean working tree says nothing about old commits. Before going public:

- Search past content: `git log -p --all -S"<suspect string>"` finds commits that added or removed it.
- Search commit metadata for personal emails: `git log --all --format='%an %ae'`.
- Run a dedicated scanner over the whole history (for example gitleaks or trufflehog; see their official docs for usage).
- Check branches, tags and stashes you plan to publish, not only the default branch.

## 3. If a secret was found

1. Rotate or revoke it at the provider. Do this first.
2. Only then remove it from history if you want a clean log (see the official git-filter-repo docs). Removal does not un-leak it: forks, clones and caches may hold copies.
3. Check provider logs for use of the old credential.

## 4. Files a public repo needs

- LICENSE with the real license text.
- README with what it is and how to install it.
- SECURITY with how to report a vulnerability (GitHub private vulnerability reporting, so no personal email is exposed).
- A Code of Conduct and a contributing guide when you expect contributors.

## 5. Settings

- Enable secret scanning and push protection in the repository settings.
- Keep CI secrets in the platform secret store.
- Review who has access before flipping visibility.

Official docs: https://docs.github.com/en/code-security/secret-scanning
