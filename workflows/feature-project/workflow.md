# Feature Project Workflow

Use this workflow for work spanning several tasks, sessions, or connected projects.

## Required structure

```text
features/<feature>/
├── description.md
├── state.yaml              # required when orchestrated
└── tasks/
    └── <task-id>/
```

## Workflow

1. Define the goal, scope, acceptance criteria, and affected projects in `description.md`.
2. Split the feature into independently verifiable tasks.
3. Record dependencies and status in `state.yaml` when orchestration is used.
4. For each task, load the relevant project's instructions before implementation.
5. Keep shared decisions at feature level and project-specific details inside the task or project configuration.
6. Complete the feature only after all required tasks and verification are finished.
