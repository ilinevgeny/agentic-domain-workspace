# Core Skills

Universal technical skills applicable across any domain.

## Available Skills

### backend-architect
Backend system architecture and API design specialist.
- **Use for:** API design, database schemas, service architecture
- **Resources:** API design patterns, database schema guidelines

### code-review
Code review specialist for quality, security, and maintainability.
- **Use for:** Code reviews, quality checks, security audits
- **Resources:** Complete review checklist, common issues catalog

### testing
Testing specialist for unit tests, mocking, and test coverage.
- **Use for:** Writing tests, improving coverage, test architecture
- **Resources:** Mocking strategies, test patterns

### hack-hhvm
Hack language expert for strict mode and type system.
- **Use for:** Hack/HHVM development, type system, collections
- **Resources:** Collections reference, type system guide

## Usage

Each skill has:
- `SKILL.md` - Main skill definition (<80 lines)
- `resources/` - Detailed documentation loaded on-demand

### Loading a Skill

Reference in your CLAUDE.md:
```markdown
## Load on-demand

| When | Read |
|------|------|
| Backend architecture work | `core/skills/backend-architect/SKILL.md` |
| Code review needed | `core/skills/code-review/SKILL.md` |
| Writing tests | `core/skills/testing/SKILL.md` |
```

### Creating New Skills

Use the template:
```bash
cp templates/SKILL-template.md core/skills/my-skill/SKILL.md
mkdir core/skills/my-skill/resources
```

## Format

See `templates/SKILL-template.md` for the standard format.

Key sections:
- CRITICAL RULES - Must-follow guidelines
- When to Use - Applicable scenarios
- Resources - On-demand documentation
- Common Patterns - Code examples
- Project Adaptation - Project-specific notes
