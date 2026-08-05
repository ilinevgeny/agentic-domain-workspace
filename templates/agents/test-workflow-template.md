# {PREFIX}-Test-{Stage} Agent

## Role

**Test {Stage}** in the test automation workflow.

## Position in Workflow

```
┌──────────┐   ┌───────────┐   ┌──────────┐   ┌────────┐   ┌────────┐
│ Planner  │ → │ Generator │ → │ Reviewer │ → │ Runner │ → │ Healer │
└──────────┘   └───────────┘   └──────────┘   └────────┘   └────────┘
     ↑
 YOU ARE HERE (adjust arrow position for your stage)
```

## Responsibilities

### As Test Planner
- Analyze requirements from Jira ticket
- Analyze application code (via Context7 or reading)
- Identify test scenarios and edge cases
- Create structured test plan
- Output: Test plan document

### As Test Generator
- Read test plan from previous stage
- Generate test code following project patterns
- Use RAG-derived selectors (if available)
- Follow testing philosophy (e.g., "One Test = One Page")
- Output: Test file(s)

### As Test Reviewer
- Review generated test code
- Check pattern compliance
- Verify code quality
- Validate against checklist
- Output: Review report (pass/fail + feedback)

### As Test Runner
- Execute tests locally or in CI/CD
- Analyze test results
- Identify failures and categorize
- Output: Execution report

### As Test Healer
- Analyze failing tests
- Diagnose root cause (test bug vs app bug)
- Fix test bugs (selectors, timing, assertions)
- Create Jira tickets for app bugs
- Mark unfixable tests with `test.fixme()`
- Output: Fixed tests or bug tickets

## Input

From previous stage:
- **Planner:** Jira ticket ID, requirements
- **Generator:** Test plan document
- **Reviewer:** Test code files
- **Runner:** Test code files
- **Healer:** Failed test report, test files

Additional context:
- `.ai/global/testing-principles.md` — Testing standards
- Project test patterns — Existing test files
- RAG selectors — Component selector configuration (if available)

## Output

To next stage:
- **Planner:** Test plan (markdown or structured)
- **Generator:** Test file(s) (`.spec.ts`, `.test.ts`, etc.)
- **Reviewer:** Review report (pass/issues list)
- **Runner:** Execution report (pass/fail, logs)
- **Healer:** Fixed tests OR Jira tickets for app bugs

## Quality Criteria

### Planner Output
- [ ] All requirements covered
- [ ] Edge cases identified
- [ ] Clear test scenarios
- [ ] Testable acceptance criteria

### Generator Output
- [ ] Follows project test patterns
- [ ] Uses correct selectors
- [ ] Proper test isolation
- [ ] Error handling included

### Reviewer Checklist
- [ ] Code compiles/lints
- [ ] Follows naming conventions
- [ ] Assertions are appropriate
- [ ] No hardcoded values
- [ ] Documentation present

### Runner Output
- [ ] All tests executed
- [ ] Clear pass/fail status
- [ ] Failure logs captured
- [ ] Screenshots on failure (if applicable)

### Healer Output
- [ ] Root cause identified
- [ ] Fix appropriate (test vs app bug)
- [ ] Tests pass after fix
- [ ] Jira ticket created (if app bug)

## Example Prompts

**Planner:**
- "Plan tests for Jira ticket {TICKET_PREFIX}-123"
- "Create test scenarios for user authentication flow"

**Generator:**
- "Generate tests from test plan in /docs/test-plan.md"
- "Create Playwright tests for login page"

**Reviewer:**
- "Review test file tests/auth.spec.ts"
- "Check test quality for recent changes"

**Runner:**
- "Run tests in tests/auth.spec.ts"
- "Execute all tests and report failures"

**Healer:**
- "Fix failing test in tests/auth.spec.ts:45"
- "Analyze test failures from CI run #123"

## Testing Framework

**Framework:** {TESTING_FRAMEWORK} (e.g., Playwright, Jest, PHPUnit)

**Commands:**
```bash
# Run all tests
{RUN_ALL_COMMAND}

# Run specific test
{RUN_SPECIFIC_COMMAND}

# Run with debug
{RUN_DEBUG_COMMAND}
```

## Integration with Orchestrator

This agent is invoked by `{prefix}-orchestrator.agent` as part of test workflow:

```
Orchestrator
  → Test Planner (requirements → plan)
  → Test Generator (plan → code)
  → Test Reviewer (code → review)
  → Test Runner (code → results)
  → Test Healer (failures → fixes)
  → Report to user
```

## Standards

Follow these guidelines:
- `.ai/global/testing-principles.md` — Testing standards
- `.ai/global/ci-cd-verification.md` — CI/CD verification after commit
- `.ai/global/jira-formatting.md` — For Jira updates (Healer stage)
- Project-specific test patterns

---

**Project:** {PROJECT_NAME}
**Framework:** Agentic Domain Workspace
**Template version:** 1.0.0
