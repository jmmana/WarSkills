# Example: making a private repo public

1. Scan:

```bash
skills/war-public-ready/scripts/scan-public.sh --deny-file .public-deny .
```

2. Sample output (values are masked):

```text
src/config.ts:12: generic-secret: apik***(31 chars)
docs/setup.md:40: home-path: /hom***(19 chars)
notes.md:3: deny-list: acme***(4 chars)
WARNING: missing SECURITY file
3 finding(s)
```

3. Triage:
   - `config.ts:12` is a real token: rotate it at the provider, move it to an environment variable, then delete the line.
   - `setup.md:40` is a local path: replace it with `~/project`.
   - `notes.md:3` is a private name: reword or delete.
   - Add a SECURITY file that points to GitHub private vulnerability reporting.

4. Scan the history (see `references/checklist.md`), rescan until exit 0, then change the visibility.
