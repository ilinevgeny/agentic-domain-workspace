---
description: Continue an orchestrated task or feature from its state file.
---

1. Find `state.yaml` under `tasks/` or `features/` using `$ARGUMENTS`.
2. Read the associated `description.md` and `plan.md` when present.
3. Select the next pending item whose dependencies are complete.
4. Load the relevant project instructions.
5. Execute one bounded item and update its state.
6. Stop when work is complete or genuinely blocked.
