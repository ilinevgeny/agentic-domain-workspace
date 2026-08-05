# Task Branch Workflow

Use this workflow for a bounded task identified by the connected project.

## 1. Load context

1. Resolve the current project through `projects/_registry.yaml`.
2. Read `projects/<project>/project.md` and its referenced files.
3. Find or create `tasks/<task-id>/description.md`.
4. Inspect the current branch and working tree.

## 2. Plan

Create `plan.md` when the task has several steps, dependencies, or meaningful risk. Keep the plan tied to the task requirements.

## 3. Execute

1. Make one focused change at a time.
2. Follow project-specific commands and conventions.
3. Add or update tests at the appropriate layer.
4. Record useful progress for multi-session work.

## 4. Review

1. Inspect the complete diff.
2. Run the project's documented checks.
3. Check related project dependencies listed in `project.md`.
4. Write `completed.md` with the result and verification performed.

Task identifiers, branch names, commit formats, and target branches are defined by each project.
