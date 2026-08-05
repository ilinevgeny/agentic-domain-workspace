# state.yaml Standard

Schema for orchestration state files.

## Two Schema Versions

| | v1 (legacy) | v2 (canonical) |
|---|-------------|----------------|
| ID field | `feature: slug` | `id: slug` |
| Type field | (implicit) | `type: feature\|task` |
| Subtasks field | `tasks:` | `subtasks:` |
| New files | NO | YES |

**Orchestrator accepts both.** New state.yaml files must use v2.
`bin/ai-workspace.sh` already creates v2 format.

---

## v2 Schema (Canonical)

### Root Level

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | Yes | Unique identifier (task ID or feature slug) |
| `type` | enum | Yes | `task` or `feature` |
| `status` | enum | Yes | `planning`, `in_progress`, `blocked`, `completed` |
| `current_task` | string | No | Current active subtask ID |

### git (optional)

| Field | Type | Description |
|-------|------|-------------|
| `feature_branch` | string | Long-lived feature branch |
| `base_branch` | string | Where feature branch was created from |
| `task_branch_pattern` | string | Template for task branches (`{task_id}` placeholder) |
| `mr_target` | string | Where MRs should target |

### phases (optional)

```yaml
phases:
  1:
    name: "Phase Name"
    tasks: [task-1, task-2]
```

### subtasks

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `title` | string | Yes | Human-readable title |
| `status` | enum | Yes | `pending`, `in_progress`, `awaiting_review`, `completed`, `blocked`, `skipped` |
| `depends_on` | list | No | Task IDs that must complete first |
| `checkpoint` | string | No | Command to verify completion |
| `agent_type` | string | No | Agent type (default: `general-purpose`) |
| `completed_date` | string | No | ISO date when completed |
| `notes` | string | No | Max 3-4 lines of context |

**Runtime fields** (set by orchestrator, not manually):

| Field | Type | Description |
|-------|------|-------------|
| `agent_id` | string | Running/completed agent ID |
| `started_at` | string | ISO timestamp |
| `failure_count` | int | Failed checkpoint attempts |
| `mr_url` | string | Merge request URL |

### last_session

| Field | Type | Description |
|-------|------|-------------|
| `date` | string | Date of last session |
| `tasks_completed` | list | Tasks completed in that session |
| `notes` | string | Session notes |

### escalate_to_user

List of conditions: `checkpoint_fails_twice`, `phase_completed`, `architectural_decision_needed`, `all_parallel_complete`.

---

## v1 Compatibility (read-only)

When reading a state.yaml with v1 fields:

```
feature: slug     →  id: slug, type: feature (inferred)
tasks:            →  subtasks:
```

Do NOT modify v1 files to v2. Orchestrator handles both transparently.

---

## Status Flow

```
pending → in_progress → awaiting_review → completed
              ↓                ↑
           blocked ──────────→┘ (after fix)
              ↓
           skipped
```
