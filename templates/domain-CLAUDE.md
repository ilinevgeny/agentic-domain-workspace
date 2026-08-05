# {{DOMAIN_NAME}} Domain

Domain-wide navigation for AI agents working across connected projects.

## Framework

The shared AI workspace is located at `{{FRAMEWORK_ROOT}}`.

## Project resolution

1. Read `{{FRAMEWORK_ROOT}}/projects/_registry.yaml`.
2. Resolve aliases to canonical project names.
3. Read `{{FRAMEWORK_ROOT}}/projects/<project>/project.md`.
4. Load the files referenced by that project.

## Shared instructions

- Framework rules: `{{FRAMEWORK_ROOT}}/global/`.
- Workflows: `{{FRAMEWORK_ROOT}}/workflows/`.
- Agents and skills: `{{FRAMEWORK_ROOT}}/agents/` and `{{FRAMEWORK_ROOT}}/core/skills/`.
- Tasks and features: `{{FRAMEWORK_ROOT}}/tasks/` and `{{FRAMEWORK_ROOT}}/features/`.

Project-specific rules override shared rules when they conflict.
