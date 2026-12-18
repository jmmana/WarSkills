<div align="center">

<img src="docs/assets/warskills-logo.svg" alt="Logo de WarSkills" width="360">

# WarSkills

**Agent Skills listas para instalar en Claude Code. Gasta menos tokens, mantén el contexto limpio.**

WarSkills es una colección creciente de Agent Skills: carpetas pequeñas de instrucciones que Claude carga solo cuando son relevantes. La primera, `war-token-optimizer`, envía cada tarea al modelo más barato que la resuelve bien y mantiene las búsquedas largas fuera de tu contexto principal.

[English](README.md) · **Español**

[![validate-skills](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml/badge.svg)](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Skills: 1](https://img.shields.io/badge/skills-1-6d5ae6)
![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-orange)
[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-agentskills.io-green)](https://agentskills.io)

</div>

| Indicador | Valor |
|---|---|
| Skills disponibles | 1 |
| Categorías | 1 (Costo y contexto) |
| Validación automática | GitHub Actions en cada PR |
| Instalación local | Un comando |
| Licencia | Apache-2.0 |

## El problema

Cada token cuesta dinero y llena la ventana de contexto. Por defecto un subagente suele heredar el modelo de la sesión principal, que a menudo es el más caro, y una sola búsqueda en el repositorio puede volcar decenas de archivos en la conversación. Los costos y los límites de uso crecen, y el contexto se llena de ruido.

## Cómo funciona

```mermaid
flowchart LR
    A[Petición del desarrollador] --> B[war-token-optimizer]
    B --> C{¿Qué tipo de tarea?}
    C -->|Buscar, leer, comprobar, edición mecánica| D[Haiku]
    C -->|Implementar, corregir, refactorizar, probar| E[Sonnet]
    C -->|Plan corto, revisión final, 2 intentos fallidos| F[Opus]
    C -.->|Solo con aprobación explícita| X[Fable]
    D & E & F --> G[Subagente aislado]
    G --> H[Resumen compacto]
    H --> I[Contexto principal limpio]
```

## Catálogo de skills

| Skill | Categoría | Qué hace | Estado | Docs |
|---|---|---|---|---|
| `war-token-optimizer` | Costo y contexto | Elige Haiku, Sonnet u Opus por tarea (Fable solo con aprobación explícita), delega búsquedas en subagentes aislados y mantiene limpio el contexto principal | v0.1.0 | [Skill](skills/war-token-optimizer/README.md) · [Enrutamiento](docs/model-routing.md) · [Catálogo](docs/skill-catalog.md) |

## Inicio rápido

```bash
git clone https://github.com/jmmana/WarSkills.git
cd WarSkills

scripts/install-skill.sh token-optimizer      # instalar una skill
scripts/install-skill.sh --all                # instalar todas las skills
scripts/install-skill.sh --all --project      # en ./.claude/skills del proyecto actual
```

- **Copia manual:** `cp -R skills/war-token-optimizer ~/.claude/skills/`
- **Otras herramientas con Agent Skills:** `scripts/install-skill.sh --all --target /path/to/skills`
- **claude.ai:** `scripts/package-skill.sh skills/war-token-optimizer` y sube `dist/war-token-optimizer.zip`.

Más opciones en [docs/installation.md](docs/installation.md).

## Usar war-token-optimizer

Prompt de ejemplo:

> Añade paginación al endpoint /users con tests.

Qué hace Claude: un subagente Haiku barato encuentra los archivos relevantes y devuelve un mapa corto, Sonnet implementa el cambio, y Haiku ejecuta los tests afectados y resume los fallos. Tu contexto principal solo ve los resúmenes. Opus se reserva para pasos cortos, como una pasada de planificación o una revisión final.

El ayudante incluido es una pista, no una autoridad:

```console
$ skills/war-token-optimizer/scripts/classify-task.sh "Add pagination to the users endpoint with tests"
sonnet  reason: implementation work (default tier)
```

## Diagramas

Delegación:

```mermaid
sequenceDiagram
    participant U as Tú
    participant M as Hilo principal
    participant H as Subagente Haiku
    participant S as Subagente Sonnet
    U->>M: Petición
    M->>H: Encargo (model: haiku)
    H-->>M: Informe compacto
    M->>S: Encargo (model: sonnet)
    S-->>M: Informe compacto
    M-->>U: Resultado
```

Flujo de contribución:

```mermaid
flowchart LR
    A[create-skill.sh] --> B[validate-skill.sh]
    B --> C[package-skill.sh]
    C --> D[install-skill.sh]
```

## Arquitectura del repositorio

```text
WarSkills/
├── skills/war-token-optimizer/   SKILL.md, references/, examples/, scripts/
├── templates/                    basic-skill, advanced-skill, plugin-skill
├── scripts/                      crear, validar, validar todo, instalar, empaquetar
├── docs/                         instalación, catálogo, enrutamiento, autoría, contribución
├── .github/workflows/            validate-skills.yml
└── README.md, README.es.md, LICENSE, NOTICE, CHANGELOG.md, ...
```

## Hoja de ruta

- [x] v0.1.0 `war-token-optimizer`
- [ ] Manifiesto de marketplace de plugins de Claude Code
- [ ] Instalación mediante la CLI abierta `skills`
- [ ] Benchmarks de tokens medidos
- [ ] Más skills (ideas: revisión de PRs con presupuesto, notas de versión, triaje de tests)
- [x] README en español

## Seguridad

Reporta vulnerabilidades en privado desde la pestaña Security ("Report a vulnerability"). Ver [SECURITY.md](SECURITY.md).

## Contribuir

Lee [CONTRIBUTING.md](CONTRIBUTING.md) y [docs/contributing.md](docs/contributing.md). Skills nuevas: [docs/creating-new-skills.md](docs/creating-new-skills.md).

## Licencia

Apache-2.0. Ver [LICENSE](LICENSE) y [NOTICE](NOTICE).

## Relacionado

[Agent-Skill-Template](https://github.com/jmmana/Agent-Skill-Template): plantilla y guías para crear tus propias Agent Skills.

## Créditos

Creado por [Juan Manuel Castillo Pinto](https://github.com/jmmana).
