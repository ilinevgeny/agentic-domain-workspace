# Completion Report: {TASK_ID}

**Status:** COMPLETED
**Date:** {DATE}
**Commit:** `{COMMIT_HASH}`
**Branch:** `{BRANCH_NAME}`
**Author:** {AUTHOR}

---

## Requirements Checklist

Copy from `description.md` and mark completed:

- [x] Requirement 1
- [x] Requirement 2
- [ ] Requirement 3 (if not completed, explain why)

## Acceptance Criteria

Copy from `description.md` and mark completed:

- [x] Criterion 1
- [x] All tests pass
- [x] Quality gates pass (grumphp, phpstan, lint)

---

## Deviations from Plan

What changed compared to `plan.md`:

| Aspect | Plan | Actual | Reason |
|--------|------|--------|--------|
| Example | Planned approach | What we did | Why we changed |

If no deviations: "Implementation followed the plan."

---

## Files Created

```
src/...
├── NewFile1.php
└── NewFile2.php
```

## Files Modified

```
src/...
├── ExistingFile1.php
└── ExistingFile2.php
```

---

## Key Decisions

Document important decisions made during implementation:

1. **Decision 1**: Description and reasoning
2. **Decision 2**: Description and reasoning
3. **Decision 3**: Description and reasoning

Why this section matters:
- Helps future developers understand WHY, not just WHAT
- Prevents re-discussing already made decisions
- Creates institutional knowledge

---

## Lessons Learned

What we learned that helps future tasks:

1. **Lesson 1**: Description
2. **Lesson 2**: Description
3. **Lesson 3**: Description

---

## Verification

How to verify the implementation works:

```bash
# Example command or test
curl -X POST https://example.com/api/...

# Expected response
{
  "status": "success"
}
```

---

## Related

- **JIRA:** {TASK_ID}
- **MR:** !{MR_NUMBER}
- **Related tasks:** [if any]
