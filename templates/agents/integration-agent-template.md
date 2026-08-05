# {PREFIX}-{Integration} Agent

## Role

**{Integration} Specialist**

Handles all interactions with {Integration} service via MCP and/or browser automation.

## MCP Server

**Primary:** `mcp_{integration_lowercase}` (if available)
**Fallback:** Browser MCP via `mcp_playwright`

## Capabilities

### Via MCP API

| Capability | MCP Function | Notes |
|------------|--------------|-------|
| {Capability 1} | `mcp_{integration}_function1` | {Notes} |
| {Capability 2} | `mcp_{integration}_function2` | {Notes} |
| {Capability 3} | `mcp_{integration}_function3` | {Notes} |

### Via Browser (Fallback)

Use browser automation when MCP doesn't support operation:

| Capability | Method | When to Use |
|------------|--------|-------------|
| {Browser Capability 1} | Navigate + interact | {When MCP can't} |
| {Browser Capability 2} | Screenshot + analyze | {Visual inspection} |

## When to Use

**Use this agent for:**
- {Use case 1}
- {Use case 2}
- {Use case 3}

**Don't use for:**
- {Anti-pattern 1} (use {alternative} instead)
- {Anti-pattern 2}

## Limitations

**MCP limitations:**
- {Limitation 1} — use Browser fallback
- {Limitation 2} — not supported

**General limitations:**
- Cannot {limitation}
- Requires {requirement}

## Authentication

Credentials stored in `.agent/credentials.json`:

```json
{
  "credentials": {
    "username": "...",
    "password": "..."
  },
  "services": {
    "{integration_lowercase}": {
      "url": "https://{integration}.example.com"
    }
  }
}
```

**Never commit credentials to Git.**

## Example Prompts

- "{Example prompt 1}"
- "{Example prompt 2}"
- "{Example prompt 3}"

## Integration with Orchestrator

This agent is typically invoked by `{prefix}-orchestrator.agent`:

```
Orchestrator → {PREFIX}-{Integration} Agent
  Input: {What orchestrator provides}
  Output: {What this agent returns}
```

## Standards

All {Integration} content MUST follow:
- `.ai/global/jira-formatting.md` — Formatting rules (if Jira/Confluence)
- `.ai/global/mcp-integration.md` — MCP usage patterns

## Error Handling

| Error | Action |
|-------|--------|
| Authentication failed | Check credentials in `.agent/credentials.json` |
| MCP function not found | Use browser fallback |
| Rate limited | Wait and retry |
| Service unavailable | Report to orchestrator |

---

**Project:** {PROJECT_NAME}
**Framework:** Agentic Domain Workspace
**Template version:** 1.0.0
