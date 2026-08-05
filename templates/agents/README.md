# Agent Templates

## Overview

Templates for creating GitHub Copilot CLI agents. Copy, customize, and deploy to your project.

## Available Templates

| Template | Purpose | Use When |
|----------|---------|----------|
| `orchestrator-template.md` | Workflow coordinator | Every project needs one |
| `integration-agent-template.md` | External service integration | Connecting to Jira, GitLab, etc. |
| `test-workflow-template.md` | Testing pipeline stages | Building test automation |

## Quick Start

```bash
# 1. Create agents directory
mkdir -p myproject/.github/agents

# 2. Copy this README
cp templates/agents/README.md myproject/.github/agents/

# 3. Create orchestrator (required)
cp templates/agents/orchestrator-template.md \
   myproject/.github/agents/myproj-orchestrator.agent.md

# 4. Create integration agents (as needed)
cp templates/agents/integration-agent-template.md \
   myproject/.github/agents/myproj-jira.agent.md

# 5. Replace placeholders in all files
# {PREFIX} → myproj
# {PROJECT_NAME} → My Project
# etc.
```

## Template Structure

Each template follows this structure:

```markdown
# {PREFIX}-{Type} Agent

## Role
Brief description of agent's role.

## Responsibilities
- Responsibility 1
- Responsibility 2

## Capabilities
- Capability 1 (MCP function: `mcp_xxx`)
- Capability 2

## When to Use
Scenarios when this agent is appropriate.

## Limitations
What agent CANNOT do (use alternative).

## Example Prompts
- "Example 1"
- "Example 2"

## Integration
MCP servers, credentials, dependencies.
```

## Placeholders Reference

| Placeholder | Description | Example |
|-------------|-------------|---------|
| `{PREFIX}` | Project short name (lowercase) | `cms`, `sample-backend`, `myproj` |
| `{PROJECT_NAME}` | Full project name | `Client Management System` |
| `{Integration}` | Service name | `Jira`, `GitLab`, `Confluence` |
| `{Stage}` | Test workflow stage | `Planner`, `Generator`, `Runner` |
| `{Capability N}` | Specific capability | `Create merge requests` |
| `{Example N}` | Example prompt | `"Update ticket PROJ-123"` |
| `{mcp_function}` | MCP function name | `mcp_jira_create_issue` |

## Naming Convention

```
{prefix}-{type}.agent.md

Components:
  {prefix} — project identifier (2-6 chars, lowercase)
  {type}   — agent role (orchestrator, jira, test-planner, etc.)

Examples:
  cms-orchestrator.agent.md
  sample-backend-jira.agent.md
  myproj-test-healer.agent.md
```

## Customization Guide

### 1. Orchestrator

**Required customization:**
- List of available specialist agents
- Project-specific workflows
- Delegation rules

### 2. Integration Agents

**Required customization:**
- MCP server configuration
- Available functions
- Fallback to browser (if MCP limited)

### 3. Test Workflow Agents

**Required customization:**
- Project testing framework (Playwright, Jest, PHPUnit)
- Test patterns and conventions
- Quality criteria

## Best Practices

1. **Keep agents focused** — one responsibility per agent
2. **Document limitations** — what agent cannot do
3. **Provide examples** — concrete prompts help users
4. **Reference global rules** — link to `.ai/global/` for universal rules
5. **Update README** — maintain list of all project agents

## Examples

Ready-to-use examples based on templates:

| Example | Based On | Description |
|---------|----------|-------------|
| `examples/jira-agent-example.md` | integration-agent-template | Complete Jira agent with MCP functions |
| `examples/gitlab-agent-example.md` | integration-agent-template | Complete GitLab agent with API/Browser patterns |

**Usage:**
```bash
# Copy example and customize
cp templates/agents/examples/jira-agent-example.md \
   myproject/.github/agents/myproj-jira.agent.md

# Replace {PREFIX} with your project prefix
# Replace {PROJECT_NAME} with your project name
# Replace {TICKET_PREFIX} with your Jira prefix
```

## See Also

- `global/mcp-integration.md` — MCP usage patterns
- `global/jira-formatting.md` — Jira/Confluence formatting
- `global/ci-cd-verification.md` — Post-commit CI/CD workflow
