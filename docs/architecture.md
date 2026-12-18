# Architecture

## Repository layout

```text
WarSkills/
├── skills/                       one folder per skill (war-<name>/)
│   └── war-<name>/               SKILL.md, README.md, references/, examples/, scripts/
├── templates/                    basic-skill, advanced-skill, plugin-skill
├── scripts/                      create, validate, validate-all, install, package, test-skills
├── tests/skills/                 one smoke test per skill (<name>.sh)
├── docs/                         installation, catalog, routing, authoring, contributing, architecture
├── .github/workflows/            validate-skills.yml
└── README.md, README.es.md, LICENSE, NOTICE, CHANGELOG.md, ...
```

## Contribution pipeline

```mermaid
flowchart LR
    A["create-skill.sh"] --> B["validate-skill.sh"]
    B --> C["test-skills.sh"]
    C --> D["package-skill.sh"]
    D --> E["install-skill.sh"]
```

Every pull request runs the same steps in CI (`validate-skills`): syntax and ShellCheck on all scripts and tests, skill validation, smoke tests, a public-readiness scan, a README check, install of all skills and packaging of each one.
