# {PROJECT_NAME} — GitHub Copilot Instructions

> **Note:** This file is automatically read by GitHub Copilot CLI.
> **Date:** {DATE}

> **Important:** All documentation in this repository MUST be written in English.

---

## Custom Agents

This repository uses specialized GitHub Copilot agents. See `.github/agents/README.md` for complete documentation.

### Available Agents

**Coordination:**
- `{prefix}-orchestrator.agent` — Main coordinator (start here for complex tasks)

**Integration:**
- `{prefix}-jira.agent` — Jira issue management
- `{prefix}-gitlab.agent` — GitLab operations
<!-- Add more as needed -->

**Workflow:**
<!-- Uncomment if using test workflow agents
- `{prefix}-test-planner.agent` — Test planning
- `{prefix}-test-generator.agent` — Test code generation
- `{prefix}-test-runner.agent` — Test execution
-->

### Agent Invocation

```bash
# Complex workflow (recommended)
copilot --agent {prefix}-orchestrator.agent -p "Your prompt here"

# Specific operations
copilot --agent {prefix}-jira.agent -p "Update {TICKET_PREFIX}-123 with progress"
copilot --agent {prefix}-gitlab.agent -p "Check MR !456 status"
```

### Interactive Mode

```bash
copilot
> /agent              # Browse available agents
> Select agent → Enter prompt
```

---

## Quick Reference

### Git Operations

- **NEVER** automatically commit/push without explicit user request
- Always show changes and wait for user approval
- Display diffs and ask for confirmation

### Commit Messages

- Format: `<type>: {TICKET_PREFIX}-<number> <description>`
- Types: feat, fix, docs, perf, refactor, style, test, chore, ci
- Example: `fix: {TICKET_PREFIX}-123 resolve null pointer in payment flow`

### Jira/Confluence

- All communication MUST be in English
- Use Wiki Markup formatting
- See `.ai/global/jira-formatting.md` for complete rules

### MCP Tools

- See `.ai/global/mcp-integration.md` for usage patterns

---

## Project-Specific Rules

{PROJECT_SPECIFIC_RULES}

<!--
Add project-specific content here:
- Tech stack
- Testing commands
- Build commands
- Domain terminology
-->

---

## Related Documentation

| Document | Purpose |
|----------|---------|
| `.github/agents/README.md` | Agent documentation |
| `.ai/global/jira-formatting.md` | Jira/Confluence formatting |
| `.ai/global/mcp-integration.md` | MCP usage patterns |
| `.ai/global/ci-cd-verification.md` | Post-commit CI/CD workflow |
| `.ai/global/coding-standards.md` | Coding standards |
| `AI_RULES.md` | Complete AI rules (if exists) |

---

**Framework:** Agentic Domain Workspace
**Template version:** 1.0.0
