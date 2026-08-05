---
description: Guided workflow for fixing an issue in any connected project.
---

Fix the issue identified by `$ARGUMENTS`.

1. Resolve the current project through `.ai/projects/_registry.yaml`.
2. Load `.ai/projects/<project>/project.md` and its referenced files.
3. Read existing task context from `.ai/tasks/<task-id>/` when present.
4. Reproduce and explain the problem.
5. Make the smallest focused change.
6. Run the commands documented by the project.
7. Update the task context with the result.

Accept any project-defined task format; do not assume a fixed prefix.
