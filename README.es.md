<div align="center">

<img src="docs/assets/warskills-logo.svg" alt="Logo de WarSkills" width="360">

# WarSkills

**Agent Skills listas para instalar para desarrolladores: código más limpio, lanzamientos más seguros, menos costo en tokens.**

WarSkills es una colección creciente de Agent Skills: carpetas pequeñas de instrucciones que Claude carga solo cuando son relevantes. Cada skill es corta, está probada y lista para instalar.

[English](README.md) · **Español**

[![validate-skills](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml/badge.svg)](https://github.com/jmmana/WarSkills/actions/workflows/validate-skills.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Skills: 11](https://img.shields.io/badge/skills-11-6d5ae6)
![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-orange)
[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-agentskills.io-green)](https://agentskills.io)

</div>

## Skills

### Calidad de código

| Skill | Qué hace |
|---|---|
| [war-naming](skills/war-naming/) | Estándar estricto de nombres según el lenguaje para archivos, funciones, variables y booleanos, verificado solo en el código modificado. |
| [war-file-splitter](skills/war-file-splitter/) | Divide archivos grandes por propósito en módulos pequeños manteniendo estable la API pública. |
| [war-reuse-first](skills/war-reuse-first/) | Busca funciones existentes antes de escribir nuevas y genera un catálogo de funciones. |
| [war-test-triage](skills/war-test-triage/) | Ejecuta solo las pruebas afectadas y resume los fallos en una causa y una corrección breves. |

### Lanzamiento

| Skill | Qué hace |
|---|---|
| [war-public-ready](skills/war-public-ready/) | Revisa un repositorio en busca de secretos, datos personales, rutas locales y archivos faltantes antes de hacerlo público. |
| [war-readme](skills/war-readme/) | Escribe y audita READMEs limpios con un par inglés/español sincronizado. |
| [war-release](skills/war-release/) | Sube versiones en los manifiestos, escribe el changelog, etiqueta y publica desde CI. |

### Arquitectura y rendimiento

| Skill | Qué hace |
|---|---|
| [war-mcp-server](skills/war-mcp-server/) | Construye y revisa servidores MCP seguros: esquemas estrictos, límites, pruebas con Inspector y publicación en el registro. |
| [war-polyglot-sdk](skills/war-polyglot-sdk/) | Mantiene un SDK consistente en Python, TypeScript, .NET y Dart con vectores de prueba compartidos. |
| [war-size-budget](skills/war-size-budget/) | Mide el tamaño gzip de la primera carga y aplica un presupuesto de tamaño en CI. |

### Costo y contexto

| Skill | Qué hace |
|---|---|
| [war-token-optimizer](skills/war-token-optimizer/) | Enruta cada tarea al modelo más barato que la resuelve bien (Haiku, Sonnet u Opus; Fable solo con aprobación explícita) y mantiene limpio el contexto principal. |

Catálogo completo con scripts y documentación: [docs/skill-catalog.md](docs/skill-catalog.md).

## Instalación y primeros pasos

```bash
git clone https://github.com/jmmana/WarSkills.git
cd WarSkills

scripts/install-skill.sh war-naming                         # una skill
scripts/install-skill.sh --all                              # todas las skills
scripts/install-skill.sh --all --project                    # en ./.claude/skills
scripts/install-skill.sh --all --target /path/to/skills     # otras herramientas Agent Skills
scripts/package-skill.sh skills/war-naming                  # zip para claude.ai (dist/)
```

Más opciones en [docs/installation.md](docs/installation.md).

## Crea las tuyas

Crea, valida y empaqueta una skill con los scripts incluidos: consulta [docs/creating-new-skills.md](docs/creating-new-skills.md). Estructura del repositorio: [docs/architecture.md](docs/architecture.md).

## Contribuir

Lee [CONTRIBUTING.md](CONTRIBUTING.md) y [docs/contributing.md](docs/contributing.md).

## Seguridad

Reporta vulnerabilidades de forma privada desde la pestaña Security ("Report a vulnerability"). Consulta [SECURITY.md](SECURITY.md).

## Licencia

Apache-2.0. Consulta [LICENSE](LICENSE) y [NOTICE](NOTICE).

## Créditos

Creado por [Juan Manuel Castillo Pinto](https://github.com/jmmana).

## Relacionado

[Agent-Skill-Template](https://github.com/jmmana/Agent-Skill-Template): una plantilla y guías para crear tus propias Agent Skills.
