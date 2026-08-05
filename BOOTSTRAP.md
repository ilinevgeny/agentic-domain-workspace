# Agentic Domain Workspace Bootstrap

This file is the entrypoint for AI agents working with the framework.

## Resolve the current project

1. Read `projects/_registry.yaml`.
2. Match the current working directory or requested alias.
3. Use the canonical project name.
4. Read `projects/<project>/project.md` and the files it references.

## Instruction order

1. Framework rules from `global/`.
2. Project configuration from `projects/<project>/`.
3. Project overrides, if present.
4. Task or feature context from `tasks/` or `features/`.

## Create a domain

```bash
DOMAIN_ROOT=/path/to/domain make bootstrap
```

The command creates machine-local configuration and can create a domain-level `CLAUDE.md` from `templates/domain-CLAUDE.md`.

## Connect a project

```bash
make new-project p=/path/to/project
make setup p=<project-name-or-alias>
```

Connected projects receive an `.ai` link to the framework and agent entrypoint links generated from their project configuration.

## Work context

- Standalone work: `tasks/<task-id>/`.
- Multi-task initiatives: `features/<feature>/`.
- Reusable procedures: `workflows/`.
- Reusable agent capabilities: `agents/` and `core/skills/`.
