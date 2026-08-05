---
name: load-task
description: Load context for a specific task by ID (e.g. PROJ-456, vs-14). Reads description, plan, progress, and completion report from the task directory. Use when starting work on a task or resuming after a break.
---

# Load Task Context

Load and summarize the context for the specified task.

## Input

The user provides a task ID, for example: `$load-task PROJ-456` or `$load-task vs-14`.

## Steps

1. **Find the task directory.** Search in order:
   - `.ai/tasks/{TASK_ID}/`
   - `.ai/features/*/tasks/{TASK_ID}/`
   - If not found, report error and stop.

2. **Read available artifacts** (skip files that don't exist):
   - `description.md` — requirements and acceptance criteria (REQUIRED)
   - `plan.md` — implementation plan. **If not found, read `solution.md` instead** (legacy name)
   - `progress.md` — current status and work log
   - `completed.md` — completion report

3. **Provide a brief summary:**
   - Task goal (from description)
   - Current status (from progress or completed)
   - Next steps to work on (if not completed)
   - If the task is inside a feature, mention the parent feature name
