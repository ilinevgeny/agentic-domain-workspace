# Repository Guidelines

Read `CLAUDE.md` first. This repository contains a reusable multi-project AI workspace, not application business logic.

Keep framework instructions independent of any company, product, local username, or fixed directory layout. Put project-specific information in `projects/<project>/` and domain-specific knowledge under `knowledge/`.

When a project is mentioned, resolve it through `projects/_registry.yaml`, then load that project's `project.md`, `CLAUDE.md`, and `AGENTS.md` when present.

Preserve progressive disclosure: root files explain navigation, while detailed instructions live near the relevant workflow, agent, skill, or project.
