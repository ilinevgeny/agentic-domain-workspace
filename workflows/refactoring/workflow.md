# Refactoring Workflow

**For improving existing code without changing behavior**

---

## When to Use

- Technical debt reduction
- Performance optimization
- Code consolidation (DRY)
- Architecture improvements
- Preparing code for new features

---

## Phase 1: Understanding (REQUIRED)

### 1.1 Define Scope

Before touching code, document:

```markdown
# Refactoring: {brief description}

## Target
- Files/modules to refactor
- Current pain points

## Goals
- [ ] Goal 1 (measurable)
- [ ] Goal 2 (measurable)

## Non-Goals
- What we're NOT changing
```

### 1.2 Understand Current State

- Read related code thoroughly
- Identify dependencies (who uses this code?)
- Check test coverage: `make phpunit --coverage`
- Document current behavior

### 1.3 Check Cross-Project Impact

Read `global/architecture-map.md`:
- Does this code affect other projects?
- Are there shared libraries involved?
- Who needs to know about changes?

---

## Phase 2: Safety Net

### 2.1 Ensure Tests Exist

**Before refactoring:**

```bash
# Check coverage
make phpunit path="tests/..." --coverage

# If coverage < 80%, write tests FIRST
```

If tests don't exist:
1. Write characterization tests (test current behavior)
2. Don't assume current behavior is correct — just document it
3. Get tests passing before any changes

### 2.2 Create Snapshot

```bash
git stash  # or commit WIP
git checkout -b refactor/{description}
```

---

## Phase 3: Execution

### 3.1 Small Steps

**Each commit should:**
- Be independently deployable
- Not break tests
- Do ONE thing

**Good commit sequence:**
```
refactor: extract PaymentValidator from PaymentService
refactor: rename processPayment to executePayment
refactor: move currency conversion to Money value object
```

**Bad:**
```
refactor: rewrite payment system  # Too big!
```

### 3.2 Refactoring Patterns

Common patterns from `global/coding-standards.md`:

| Smell | Refactoring |
|-------|-------------|
| Long method | Extract Method |
| Large class | Extract Class |
| Duplicated code | Extract to shared function/service |
| Primitive obsession | Introduce Value Object |
| Feature envy | Move Method |
| Long parameter list | Introduce Parameter Object |

### 3.3 Run Tests After Each Change

```bash
# After EVERY change
make phpunit path="tests/..."

# If tests fail — revert immediately
git checkout -- .
```

---

## Phase 4: Verification

### 4.1 Behavior Unchanged

- All existing tests pass
- No new bugs introduced
- API contracts preserved (if public)

### 4.2 Goals Achieved

Check against Phase 1 goals:
- [ ] Measurable improvement verified
- [ ] Code is cleaner/simpler
- [ ] Performance improved (if goal)

### 4.3 Self-Review

Run `/self-review` before commit.

---

## Phase 5: Completion

### 5.1 Documentation

If architecture changed:
- Update relevant documentation
- Update `architecture-map.md` if needed

### 5.2 Commit Message

```
refactor(scope): brief description

- What was improved
- Why this approach
- Any breaking changes (should be none)
```

### 5.3 PR Description

```markdown
## Refactoring: {title}

### Motivation
Why this refactoring was needed

### Changes
- List of improvements

### Testing
How behavior was verified unchanged

### Metrics (if applicable)
- Before: X
- After: Y
```

---

## Anti-Patterns

### DON'T

- Refactor and add features in same PR
- Refactor without tests
- Make large changes in one commit
- Change behavior "while you're there"
- Refactor code you don't understand

### DO

- One refactoring per PR
- Test before and after each change
- Small, reversible steps
- Understand before changing
- Document why

---

## Templates

See `workflows/refactoring/templates/`:
- `refactoring-plan.md.tpl` — planning template
