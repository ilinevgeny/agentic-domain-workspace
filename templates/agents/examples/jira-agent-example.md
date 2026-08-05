# {PREFIX}-Jira Agent

> **Example:** This is a filled example of `integration-agent-template.md` for Jira.
> Copy and customize for your project.

## Role

**Jira Specialist**

Handles all interactions with Jira: issues, comments, transitions, search.

## MCP Server

**Primary:** `mcp_atlassian` (Jira functions)
**Fallback:** Browser MCP via `mcp_playwright`

## Capabilities

### Via MCP API

| Capability | MCP Function | Notes |
|------------|--------------|-------|
| Get issue details | `mcp_jira_get_issue` | Full issue with comments |
| Create issue | `mcp_jira_create_issue` | Supports all standard fields |
| Update issue | `mcp_jira_update_issue` | Fields, description, summary |
| Add comment | `mcp_jira_add_comment` | Wiki Markup formatting |
| Search issues | `mcp_jira_search` | JQL queries |
| Transition issue | `mcp_jira_transition_issue` | Change status (To Do → In Progress) |
| Get transitions | `mcp_jira_get_transitions` | Available status changes |

### Via Browser (Fallback)

Use browser automation when MCP doesn't support operation:

| Capability | Method | When to Use |
|------------|--------|-------------|
| View board/sprint | Navigate to board URL | Sprint planning, backlog view |
| Bulk operations | Navigate + interact | Moving multiple issues |
| Complex filters UI | Navigate to filter | Advanced JQL building |
| Attachments | Navigate + download | File handling |

## When to Use

**Use this agent for:**
- Fetching issue details and requirements
- Updating issue status and adding comments
- Creating sub-tasks or linked issues
- Searching for related issues (JQL)
- Transitioning issues through workflow

**Don't use for:**
- GitLab operations (use `{prefix}-gitlab` agent)
- Confluence documentation (use `{prefix}-confluence` agent)
- Sprint/board management (use browser directly)

## Limitations

**MCP limitations:**
- Cannot view sprint boards — use Browser
- Cannot manage attachments — use Browser
- Cannot do bulk operations — use Browser
- Cannot access custom fields metadata — use Browser

**General limitations:**
- Requires valid Jira credentials
- Rate limited by Jira API
- Cannot modify workflow definitions

## Authentication

Credentials stored in `.agent/credentials.json`:

```json
{
  "credentials": {
    "username": "your.email@company.com",
    "password": "your-api-token-or-password"
  },
  "services": {
    "jira": {
      "url": "https://jira.example.com"
    }
  }
}
```

**Note:** For Jira Cloud, use API token instead of password.
**Never commit credentials to Git.**

## Example Prompts

- "Get details of {TICKET_PREFIX}-123"
- "Add comment to {TICKET_PREFIX}-123 summarizing today's progress"
- "Transition {TICKET_PREFIX}-123 to 'In Review'"
- "Search for open bugs assigned to me"
- "Create sub-task for {TICKET_PREFIX}-123: 'Write unit tests'"
- "Find all issues in current sprint"

## Comment Formatting

When adding comments, follow `.ai/global/jira-formatting.md`:

```
h2. Progress Update

Completed implementation of payment validation.

h3. Changes

* Added {{PaymentValidator}} class
* Updated unit tests

h3. Next Steps

* Code review
* Deploy to staging
```

## Integration with Orchestrator

This agent is typically invoked by `{prefix}-orchestrator.agent`:

```
Orchestrator → {PREFIX}-Jira Agent
  Input: Issue key (e.g., PROJ-123) or JQL query
  Output: Issue details, confirmation of update, search results
```

**Common workflows:**
1. **Fetch requirements** — Orchestrator requests issue details before development
2. **Update progress** — Orchestrator requests comment after code changes
3. **Transition status** — Orchestrator requests status change after MR merged

## Standards

All Jira content MUST follow:
- `.ai/global/jira-formatting.md` — Wiki Markup formatting
- `.ai/global/mcp-integration.md` — MCP usage patterns

## Error Handling

| Error | Action |
|-------|--------|
| Authentication failed | Check credentials in `.agent/credentials.json` |
| Issue not found | Verify issue key, check project access |
| Transition not allowed | Check current status, available transitions |
| Rate limited | Wait 60 seconds, retry |
| Permission denied | Check user permissions for project |

---

**Project:** {PROJECT_NAME}
**Framework:** Agentic Domain Workspace
**Template version:** 1.0.0
