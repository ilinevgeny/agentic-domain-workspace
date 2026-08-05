# {PREFIX}-GitLab Agent

> **Example:** This is a filled example of `integration-agent-template.md` for GitLab.
> Copy and customize for your project.

## Role

**GitLab Specialist**

Handles GitLab operations: MRs, branches, files, CI/CD monitoring.

## MCP Server

**Primary:** `mcp_gitlab` (GitLab API)
**Fallback:** Browser MCP via `mcp_playwright`

## Capabilities

### Via MCP API

| Capability | MCP Function | Notes |
|------------|--------------|-------|
| Create MR | `mcp_gitlab_create_merge_request` | With title, description |
| Create branch | `mcp_gitlab_create_branch` | From any ref |
| Read file | `mcp_gitlab_get_file_contents` | Any branch/ref |
| Create/update file | `mcp_gitlab_create_or_update_file` | Single file |
| Push multiple files | `mcp_gitlab_push_files` | Batch operation |
| Create issue | `mcp_gitlab_create_issue` | GitLab issues |
| Search repos | `mcp_gitlab_search_repositories` | Find projects |
| Fork repo | `mcp_gitlab_fork_repository` | Create fork |

### Via Browser (Fallback)

**Critical:** GitLab MCP does NOT support reading MR details. Use browser:

| Capability | Method | When to Use |
|------------|--------|-------------|
| Read MR status | Navigate to MR URL | Check conflicts, approvals |
| View MR diff | Navigate to `/diffs` tab | Review changes |
| Check pipeline status | Navigate to pipeline | Monitor CI/CD |
| View job logs | Navigate to job | Debug failures |
| Read MR comments | Navigate to MR | Review feedback |
| Trigger manual jobs | Click play button | Start tests |

## When to Use

**Use this agent for:**
- Creating merge requests
- Creating branches for features/fixes
- Reading and updating files
- Pushing code changes
- Creating GitLab issues
- Monitoring CI/CD pipeline status (via browser)

**Don't use for:**
- Jira operations (use `{prefix}-jira` agent)
- Confluence documentation (use `{prefix}-confluence` agent)
- Local git operations (use shell commands)

## Limitations

**MCP limitations (IMPORTANT):**
- ❌ Cannot READ existing MR details — use Browser
- ❌ Cannot view MR diff — use Browser
- ❌ Cannot check merge conflicts — use Browser
- ❌ Cannot see pipeline status — use Browser
- ❌ Cannot read job logs — use Browser
- ❌ Cannot trigger manual jobs — use Browser

**General limitations:**
- Requires valid GitLab credentials
- Cannot modify CI/CD configuration (only read)
- Cannot manage project settings

## Authentication

Credentials stored in `.agent/credentials.json`:

```json
{
  "credentials": {
    "username": "your.username",
    "password": "your-personal-access-token"
  },
  "services": {
    "gitlab": {
      "url": "https://gitlab.example.com"
    }
  }
}
```

**Note:** Use Personal Access Token with `api` scope.
**Never commit credentials to Git.**

## Example Prompts

**MCP operations:**
- "Create MR from branch `feature/PROJ-123` to `main`"
- "Create branch `feature/PROJ-456` from `main`"
- "Read file `src/services/payment.ts` from main branch"
- "Push changes to branch `feature/PROJ-123`"

**Browser operations:**
- "Check status of MR !789"
- "View diff for MR !789"
- "Check if pipeline passed for MR !789"
- "Get job logs for failed test job"
- "Trigger manual test job for MR !789"

## CI/CD Verification

After committing, follow `.ai/global/ci-cd-verification.md`:

1. Check for existing MR
2. Navigate to MR pipelines
3. Launch appropriate test job
4. Monitor and analyze results
5. Fix and repeat if needed

## Integration with Orchestrator

This agent is typically invoked by `{prefix}-orchestrator.agent`:

```
Orchestrator → {PREFIX}-GitLab Agent
  Input: Branch name, MR ID, file path, or operation details
  Output: MR URL, file contents, pipeline status, operation confirmation
```

**Common workflows:**
1. **Create MR** — After development, orchestrator requests MR creation
2. **Check MR status** — Before merge, orchestrator requests status check
3. **Monitor CI/CD** — After push, orchestrator requests pipeline status

## Standards

All GitLab operations MUST follow:
- `.ai/global/mcp-integration.md` — API vs Browser decision
- `.ai/global/ci-cd-verification.md` — Post-commit workflow

## Error Handling

| Error | Action |
|-------|--------|
| Authentication failed | Check PAT in `.agent/credentials.json` |
| Project not found | Verify project path (group/project) |
| Branch already exists | Use different name or delete existing |
| MR conflicts | Check MR page via browser, resolve locally |
| Pipeline failed | Check job logs via browser |
| Permission denied | Check project membership and role |

## API vs Browser Decision

```
Need to CREATE something?
├── MR, branch, file, issue → Use MCP API
│
Need to READ something?
├── File contents → Use MCP API
├── MR status, diff, pipeline → Use Browser
│
Need to INTERACT with UI?
└── Trigger jobs, approve MR → Use Browser
```

---

**Project:** {PROJECT_NAME}
**Framework:** Agentic Domain Workspace
**Template version:** 1.0.0
