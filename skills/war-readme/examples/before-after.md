# Before and after

## Before

```markdown
# SuperTool
SuperTool is a blazing fast, powerful, revolutionary toolkit. 10x faster!
Table of contents: ...
## Features
(40 bullets)
## Installation
(far below the fold)
TODO: add usage
```

Problems: unproven adjectives, an unmeasured number, install buried, a TODO, no badges, no license section.

## After

```markdown
<div align="center">

# SuperTool

Format logs from the command line.

Reads a log file and prints it grouped by level. Small, no dependencies.

[![CI](https://img.shields.io/github/actions/workflow/status/OWNER/REPO/ci.yml)](https://github.com/OWNER/REPO/actions)
[English](README.md) | [Espanol](README.es.md)

</div>

## Quick start

    npm install -g supertool
    supertool app.log

## Documentation

[Full options](docs/options.md)

## License

[Apache-2.0](LICENSE)
```

What changed: adjectives and the "10x" claim removed (no measurement to link), install on the first screen, 40 bullets moved to `docs/options.md`, TODO removed, real badge added, license and language switch added.
