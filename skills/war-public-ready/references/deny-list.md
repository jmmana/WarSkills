# Deny and allow lists

## `.public-deny`

One word or phrase per line, matched case-insensitively as a plain string. Lines starting with `#` are comments.

Good entries:

- private project, product and client names;
- internal hostnames and domains;
- codenames and ticket prefixes;
- your own username if it appears in paths.

Avoid very short or common words: every substring match is a finding.

Pass it with `--deny-file`, or keep it at the repository root as `.public-deny` and it is picked up by default. The deny file itself is skipped by the scan, so keep it out of the public repo if its words are private (add it to `.gitignore`).

## `.public-allow`

One extended regex per line, matched against the flagged text (not the whole line). Use it for a known false positive that cannot take an inline marker, such as a generated file.

For a single line, an inline comment `public-ready: allow` is simpler and stays next to the code. Always say why in the same comment.

## Maintenance

- Review the deny list at every release.
- Remove entries for names that became public.
- Never use the allow file to hide a real secret: rotate it instead.
