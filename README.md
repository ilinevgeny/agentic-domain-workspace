# Agentic Domain Workspace

Reusable agentic framework for connecting multiple software projects under one domain.

## What it provides

- a central registry of projects and aliases;
- shared instructions for AI coding agents;
- project-specific `CLAUDE.md` and `AGENTS.md` entrypoints;
- reusable agents, skills, commands, workflows, and templates;
- task and feature workspaces shared across projects.

## Quick start

```bash
git clone https://github.com/ilinevgeny/agentic-domain-workspace.git
cd agentic-domain-workspace
DOMAIN_ROOT=/path/to/your/domain make bootstrap
make new-project p=/path/to/your/project
make ls
make setup p=<project-name>
```

`DOMAIN_ROOT` is the directory that contains the projects managed by this framework. It can have any name and can be located anywhere.

## Layout

```text
<domain-root>/
├── agentic-domain-workspace/  # this framework
├── project-one/
│   ├── .ai -> ../agentic-domain-workspace
│   ├── CLAUDE.md
│   └── AGENTS.md
└── project-two/
```

Project definitions live in `projects/_registry.yaml`. Domain-wide instructions are created from `templates/domain-CLAUDE.md`.

See `BOOTSTRAP.md` for the instruction-loading model and `docs/ONBOARDING.md` for setup details.
