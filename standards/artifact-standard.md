# Artifact Standard

Defines the required and optional files for tasks and features.

---

## Task Artifacts

| File | Required | Source of Truth for |
|------|----------|---------------------|
| `description.md` | **REQUIRED** at creation | Title, requirements, acceptance criteria |
| `plan.md` | OPTIONAL (recommended for effort ≥ medium) | Implementation approach and steps |
| `progress.md` | OPTIONAL (for multi-session tasks) | Work log by session |
| `completed.md` | **REQUIRED** at completion | What was done, deviations, lessons learned |

**Legacy:** Some existing tasks use `solution.md` instead of `plan.md`. Commands read `plan.md` first, `solution.md` as fallback. New tasks must use `plan.md`.

---

## Feature Artifacts

| File | Required |
|------|----------|
| `description.md` | **REQUIRED** |
| `state.yaml` | REQUIRED for orchestrated features, OPTIONAL otherwise |
| `tasks/` | REQUIRED if feature has subtasks |

---

## Source of Truth Rules

- **Title + requirements** → `description.md` (always exists, always authoritative)
- **Status + orchestration** → `state.yaml` (if present)
- `state.yaml` `title:` duplicates the title for orchestrator convenience — not authoritative
- `state.yaml` `notes:` — max 3-4 lines of hints; details belong in `description.md`
- **Implementation approach** → `plan.md`
- **Completion details** → `completed.md`
