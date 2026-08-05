---
name: workflow-validator
description: Validate that task and feature artifacts follow the shared workflow.
---

# Workflow Validator

1. Resolve the current project through the registry.
2. Detect matching context under `tasks/` or `features/`.
3. Check required artifacts defined in `standards/artifact-standard.md`.
4. Verify that state and progress agree with the current repository changes.
5. Report missing or inconsistent artifacts with exact paths.

Accept any project-defined task prefix and branch naming rule.
