# Security Policy

## Reporting a vulnerability

Please do not open a public issue for security problems. Use GitHub private vulnerability reporting: go to the repository's **Security** tab and choose **Report a vulnerability**.

Include what you found, how to reproduce it, and the files involved. You will get an answer as soon as the maintainer can review it.

## Scope

WarSkills ships Markdown instructions and small shell scripts. Relevant reports include scripts that run unsafe commands, skills that could leak secrets, or CI workflow weaknesses.

## Supported versions

Only the latest release receives fixes.

## For skill authors

- Never commit secrets, tokens or personal data.
- Keep scripts small, readable and free of network calls unless the skill needs them and says so.
- Review every script before running it.
