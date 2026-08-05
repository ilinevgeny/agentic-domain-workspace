# Agentic Domain Workspace

This repository is a reusable orchestration layer for AI-assisted development across multiple projects. It is not a business application.

## Start here

1. Read `projects/_registry.yaml`.
2. Resolve the requested project name or alias.
3. Read `projects/<project>/project.md`.
4. Load the files listed by that project.
5. Apply project rules over shared rules when they conflict.

## Main locations

- `projects/` — project registry and project-specific instructions.
- `global/` — rules shared by all connected projects.
- `agents/` and `core/skills/` — reusable agent roles and skills.
- `workflows/` — task, feature, and refactoring workflows.
- `templates/` — templates for domains, projects, tasks, and agents.
- `tasks/` and `features/` — work context managed by the framework.
- `bin/` — setup and workspace commands.

Use `<domain-root>`, `<framework-root>`, and `<project>` in reusable documentation. Never add machine-specific absolute paths or names of private projects to framework-level instructions.
