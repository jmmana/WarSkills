# war-public-ready

An Agent Skill for Claude Code that checks a repository before it goes public or before each release. It finds secrets, tokens, personal emails, absolute home paths and private names, and warns about a missing LICENSE, README or SECURITY file.

## Install

From the WarSkills repository root:

```bash
scripts/install-skill.sh war-public-ready
```

## Usage

Ask: "Is this repo safe to make public?" or run the scanner directly:

```bash
skills/war-public-ready/scripts/scan-public.sh --deny-file .public-deny .
```

Output is `file:line: rule: masked-match`. Exit 0 clean, 1 findings, 64 usage error.

## Files

| Path | Purpose |
|---|---|
| `SKILL.md` | Rules and workflow |
| `scripts/scan-public.sh` | The scanner |
| `references/checklist.md` | Go-public checklist, history scan, rotation |
| `references/deny-list.md` | Deny and allow files |
| `examples/going-public.md` | Worked example |
