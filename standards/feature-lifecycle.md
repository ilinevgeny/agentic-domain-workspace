# Feature Lifecycle

Stages a feature goes through, with required artifacts at each stage.

---

## Stages

```
CREATE → PLANNING → IN_PROGRESS → COMPLETED → ARCHIVED
```

---

## Artifacts by Stage

| Stage | Required Artifacts | Notes |
|-------|-------------------|-------|
| **CREATE** | `description.md` | Minimal: title + high-level goal |
| **PLANNING** | `description.md` (filled) | Optionally add `state.yaml` |
| **IN_PROGRESS** | `state.yaml` (if orchestrated), `tasks/` with ≥1 task | Tasks follow artifact-standard |
| **COMPLETED** | All tasks have `completed.md` | Feature-level `completed.md` optional |
| **ARCHIVED** | Moved to `features/_archive/` | Preserves all artifacts |

---

## Stage Transitions

### CREATE → PLANNING
- Fill `description.md` with requirements and acceptance criteria
- Decide if feature needs orchestration (`state.yaml`)

### PLANNING → IN_PROGRESS
- Create first task in `tasks/`
- If orchestrated: create `state.yaml` with v2 schema

### IN_PROGRESS → COMPLETED
- All tasks have `completed.md`
- `state.yaml` status set to `completed` (if exists)
- `progress.md` updated with final status (if exists)

### COMPLETED → ARCHIVED
- Move feature directory to `features/_archive/`
- Update any references
