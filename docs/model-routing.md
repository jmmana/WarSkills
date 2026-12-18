# Model routing

WarSkills' first skill, [war-token-optimizer](../skills/war-token-optimizer/SKILL.md), routes each task to the cheapest model that does it well.

| Tier | Model | Use for | Never for |
|---|---|---|---|
| 1 | Haiku | Explore and search a repo; read and summarize files or logs; run tests, linters and checks and summarize failures; mechanical edits (rename, move, format, bump versions); classify or triage | Design decisions, subtle bugs |
| 2 | Sonnet | Default worker: implement features, fix bugs, refactor, write tests and docs, multi-file changes | (default tier) |
| 3 | Opus | Short, bounded steps only: one planning pass that writes a plan file; one final review before a PR that touches core code or a public API; a step Sonnet failed twice; hard trade-offs with no clear answer | Long-running implementation, searches, mechanical work |
| 4 | Fable | Only when the user explicitly approves it (for example a critical security review) | Anything without that approval |

Typical chain: Opus plans, Sonnet implements, Haiku verifies.

## Read more

- [Choosing and escalating models](../skills/war-token-optimizer/references/model-routing.md)
- [Token efficiency habits](../skills/war-token-optimizer/references/token-efficiency.md)
- [Context management](../skills/war-token-optimizer/references/context-management.md)
- [Subagents and the optional guard hook](../skills/war-token-optimizer/references/subagents.md)
- [Worked examples](../skills/war-token-optimizer/examples/)
