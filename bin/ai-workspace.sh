#!/bin/bash

# Agentic Domain Workspace CLI
# Manages AI instructions across projects

set -e

AI_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ -f "$AI_ROOT/workspace.env" ]; then
    # Machine-local paths created by bootstrap.
    source "$AI_ROOT/workspace.env"
fi
DOMAIN_ROOT="${DOMAIN_ROOT:-$(cd "$AI_ROOT/.." && pwd)}"
PROJECTS_DIR="$AI_ROOT/projects"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

REGISTRY_FILE="$PROJECTS_DIR/_registry.yaml"

TEMPLATES_DIR="$AI_ROOT/templates"

usage() {
    echo "Agentic Domain Workspace CLI"
    echo ""
    echo "Usage: $0 <command> [options]"
    echo ""
    echo "Commands:"
    echo "  init-domain                   Initialize domain with global CLAUDE.md template"
    echo "  list-projects                 List all configured projects (with aliases)"
    echo "  setup <project>               Setup symlinks for a project (by name or alias)"
    echo "  new-project <path>            Create and setup a new project from path"
    echo "  remove-project <name>         Remove project from framework (by name or alias)"
    echo "  sync <project>                Regenerate CLAUDE.md and AGENTS.md for a project"
    echo "  sync-all                      Sync all projects"
    echo "  new-task <slug>               Create new task directory (any slug accepted)"
    echo "  complete <slug>               Mark task as completed"
    echo "  new-feature <slug>            Create new feature directory"
    echo "  complete-feature <slug>       Mark feature as completed"
    echo "  new-feature-task <f> <t>      Create task within a feature"
    echo "  status                        Show workspace status"
    echo ""
    echo "Examples:"
    echo "  $0 init-domain"
    echo "  $0 list-projects"
    echo "  $0 setup sample-backend"
    echo "  $0 setup sample-worker                  # alias for sample-worker"
    echo "  $0 new-project ../plugins/my-plugin"
    echo "  $0 remove-project sample-worker         # removes projects/sample-worker/ (if exists as orphan)"
    echo "  $0 new-task PROJ-456"
    echo "  $0 complete PROJ-456"
    echo "  $0 new-feature payment-refunds"
    echo "  $0 new-feature-task payment-refunds 1"
    echo "  $0 complete-feature payment-refunds"
}

# Resolve project name or alias to canonical name
# Returns: canonical name if found, empty string if not
resolve_project() {
    local input="$1"

    # If no registry, just return input
    if [ ! -f "$REGISTRY_FILE" ]; then
        echo "$input"
        return
    fi

    # Check if input is a canonical project name
    if grep -q "^  $input:" "$REGISTRY_FILE" 2>/dev/null; then
        echo "$input"
        return
    fi

    # Check if input is an alias
    local canonical
    canonical=$(grep -B10 "aliases:.*\[$input\]" "$REGISTRY_FILE" 2>/dev/null | grep -E "^  [a-z]" | tail -1 | sed 's/://g' | tr -d ' ')
    if [ -n "$canonical" ]; then
        echo "$canonical"
        return
    fi

    # Try more flexible alias matching (alias in list)
    canonical=$(awk -v alias="$input" '
        /^  [a-z]/ { current = $1; gsub(/:/, "", current) }
        /aliases:/ && $0 ~ alias { print current; exit }
    ' "$REGISTRY_FILE" 2>/dev/null)

    if [ -n "$canonical" ]; then
        echo "$canonical"
        return
    fi

    # Not found in registry, return input as-is (might be orphan dir)
    echo "$input"
}

# Check if project exists in registry
project_in_registry() {
    local name="$1"
    if [ ! -f "$REGISTRY_FILE" ]; then
        return 1
    fi
    grep -q "^  $name:" "$REGISTRY_FILE" 2>/dev/null
}

# Get aliases for a project
get_project_aliases() {
    local name="$1"
    if [ ! -f "$REGISTRY_FILE" ]; then
        return
    fi
    awk -v proj="$name" '
        $0 ~ "^  "proj":" { found=1 }
        found && /aliases:/ {
            gsub(/.*aliases: *\[/, "");
            gsub(/\].*/, "");
            print;
            exit
        }
        found && /^  [a-z]/ && !/aliases/ { exit }
    ' "$REGISTRY_FILE" 2>/dev/null
}

init_domain() {
    local domain_name=$(basename "$DOMAIN_ROOT")
    local domain_claude="$DOMAIN_ROOT/CLAUDE.md"
    local template="$TEMPLATES_DIR/domain-CLAUDE.md"

    echo -e "${BLUE}Initializing domain: $domain_name${NC}"
    echo ""

    # Check if template exists
    if [ ! -f "$template" ]; then
        echo -e "${RED}Error: Template not found: $template${NC}"
        exit 1
    fi

    # Check if CLAUDE.md already exists
    if [ -f "$domain_claude" ]; then
        echo -e "${YELLOW}Warning: $domain_claude already exists${NC}"
        echo ""
        read -p "Overwrite? [y/N] " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo -e "${YELLOW}Aborted${NC}"
            exit 0
        fi
    fi

    # Copy template and replace placeholders
    sed \
        -e "s|{{DOMAIN_NAME}}|$domain_name|g" \
        -e "s|{{DOMAIN_ROOT}}|$DOMAIN_ROOT|g" \
        -e "s|{{FRAMEWORK_ROOT}}|$AI_ROOT|g" \
        "$template" > "$domain_claude"

    echo -e "  ${GREEN}✓${NC} Created $domain_claude"
    echo ""
    echo -e "${GREEN}Done!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Review and customize $domain_claude"
    echo "  2. Add domain-specific rules (shared terminology, naming, etc.)"
    echo "  3. Run: $0 setup <project> to setup first project"
}

list_projects() {
    echo -e "${BLUE}Configured projects:${NC}"

    # First show projects from registry
    if [ -f "$REGISTRY_FILE" ]; then
        while IFS= read -r line; do
            if [[ "$line" =~ ^[[:space:]]{2}[a-z] ]]; then
                local name=$(echo "$line" | sed 's/://g' | tr -d ' ')
                local aliases=$(get_project_aliases "$name")
                local dir="$PROJECTS_DIR/$name"

                if [ -d "$dir" ]; then
                    if [ -n "$aliases" ] && [ "$aliases" != "[]" ]; then
                        echo -e "  ${GREEN}✓${NC} $name  ${YELLOW}(aliases: $aliases)${NC}"
                    else
                        echo -e "  ${GREEN}✓${NC} $name"
                    fi
                else
                    echo -e "  ${RED}✗${NC} $name (missing directory)"
                fi
            fi
        done < "$REGISTRY_FILE"
    fi

    # Then show orphan directories (not in registry)
    local has_orphans=false
    for dir in "$PROJECTS_DIR"/*/; do
        if [ -d "$dir" ]; then
            local name=$(basename "$dir")
            if [ "$name" != "_*" ] && ! project_in_registry "$name"; then
                if [ "$has_orphans" = false ]; then
                    echo ""
                    echo -e "${YELLOW}Orphan directories (not in registry):${NC}"
                    has_orphans=true
                fi
                echo -e "  ${YELLOW}○${NC} $name"
            fi
        fi
    done
}

setup_project() {
    local input="$1"
    if [ -z "$input" ]; then
        echo -e "${RED}Error: Project name or alias required${NC}"
        exit 1
    fi

    local project
    project=$(resolve_project "$input")
    local project_dir="$PROJECTS_DIR/$project"

    if [ ! -d "$project_dir" ]; then
        echo -e "${RED}Error: Project '$input' not found${NC}"
        exit 1
    fi

    # Read project path from project.md (supports relative paths like ../sample-backend)
    local target_path
    local raw_path
    raw_path=$(grep -E "^path:" "$project_dir/project.md" 2>/dev/null | head -1 | sed 's/path: *//')

    if [ -z "$raw_path" ]; then
        echo -e "${YELLOW}Warning: No path in project.md, using default${NC}"
        target_path="$DOMAIN_ROOT/$project"
    elif [[ "$raw_path" == /* ]]; then
        # Absolute path (legacy support)
        target_path="$raw_path"
    elif [[ "$raw_path" == \$DOMAIN_ROOT/* ]]; then
        # Variable path like $DOMAIN_ROOT/sample-backend
        target_path="${raw_path/\$DOMAIN_ROOT/$DOMAIN_ROOT}"
    else
        # Relative path from the framework root (e.g., ../sample-backend, ../../plugins/foo)
        # Use Python for reliable path resolution
        target_path=$(python3 -c "import os; print(os.path.normpath(os.path.join('$AI_ROOT', '$raw_path')))")
    fi

    if [ ! -d "$target_path" ]; then
        echo -e "${RED}Error: Target path does not exist: $target_path${NC}"
        exit 1
    fi

    if [ "$input" != "$project" ]; then
        echo -e "${BLUE}Setting up $project (from alias: $input)...${NC}"
    else
        echo -e "${BLUE}Setting up $project...${NC}"
    fi

    # Create symlink for .ai directory (hidden/service directory)
    local ai_link="$target_path/.ai"
    if [ -L "$ai_link" ]; then
        rm "$ai_link"
    elif [ -e "$ai_link" ]; then
        echo -e "${YELLOW}Warning: $ai_link exists and is not a symlink. Skipping.${NC}"
    fi

    if [ ! -e "$ai_link" ]; then
        ln -s "$AI_ROOT" "$ai_link"
        echo -e "  ${GREEN}✓${NC} Created .ai -> $AI_ROOT"
    fi

    # Create symlinks for CLAUDE.md and AGENTS.md
    local claude_src="$project_dir/CLAUDE.md"
    local agents_src="$project_dir/AGENTS.md"

    if [ -f "$claude_src" ]; then
        local claude_link="$target_path/CLAUDE.md"
        if [ -L "$claude_link" ] || [ ! -e "$claude_link" ]; then
            rm -f "$claude_link"
            ln -s ".ai/projects/$project/CLAUDE.md" "$claude_link"
            echo -e "  ${GREEN}✓${NC} Created CLAUDE.md symlink"
        else
            echo -e "  ${YELLOW}○${NC} CLAUDE.md exists (not a symlink)"
        fi
    fi

    if [ -f "$agents_src" ]; then
        local agents_link="$target_path/AGENTS.md"
        if [ -L "$agents_link" ] || [ ! -e "$agents_link" ]; then
            rm -f "$agents_link"
            ln -s ".ai/projects/$project/AGENTS.md" "$agents_link"
            echo -e "  ${GREEN}✓${NC} Created AGENTS.md symlink"
        else
            echo -e "  ${YELLOW}○${NC} AGENTS.md exists (not a symlink)"
        fi
    fi

    # Setup .claude directory with proper structure
    # Pattern: real directory with symlinks inside + project-specific settings.local.json
    setup_claude_config "$target_path" "$project_dir"

    echo -e "${GREEN}Done!${NC}"
}

setup_claude_config() {
    local target_path="$1"
    local project_dir="$2"
    local claude_dir="$target_path/.claude"

    # If .claude is a symlink (old pattern), remove it
    if [ -L "$claude_dir" ]; then
        rm "$claude_dir"
        echo -e "  ${YELLOW}○${NC} Removed old .claude symlink (upgrading to new pattern)"
    fi

    # Create real .claude directory
    mkdir -p "$claude_dir"

    # Symlink hooks from framework
    if [ -d "$AI_ROOT/.claude/hooks" ]; then
        local hooks_link="$claude_dir/hooks"
        if [ -L "$hooks_link" ] || [ ! -e "$hooks_link" ]; then
            rm -f "$hooks_link"
            ln -s "../.ai/.claude/hooks" "$hooks_link"
            echo -e "  ${GREEN}✓${NC} Created .claude/hooks symlink"
        fi
    fi

    # Symlink commands from framework
    if [ -d "$AI_ROOT/.claude/commands" ]; then
        local commands_link="$claude_dir/commands"
        if [ -L "$commands_link" ] || [ ! -e "$commands_link" ]; then
            rm -f "$commands_link"
            ln -s "../.ai/.claude/commands" "$commands_link"
            echo -e "  ${GREEN}✓${NC} Created .claude/commands symlink"
        fi
    fi

    # Symlink settings.json from framework (shared permissions)
    if [ -f "$AI_ROOT/.claude/settings.json" ]; then
        local settings_link="$claude_dir/settings.json"
        if [ -L "$settings_link" ] || [ ! -e "$settings_link" ]; then
            rm -f "$settings_link"
            ln -s "../.ai/.claude/settings.json" "$settings_link"
            echo -e "  ${GREEN}✓${NC} Created .claude/settings.json symlink"
        fi
    fi

    # Generate project-specific settings.local.json with enabledPlugins
    generate_settings_local "$claude_dir" "$project_dir"
}

generate_settings_local() {
    local claude_dir="$1"
    local project_dir="$2"
    local settings_local="$claude_dir/settings.local.json"

    # Read tech_stack from project.md
    local tech_stack=""
    if [ -f "$project_dir/project.md" ]; then
        tech_stack=$(grep -E "^tech_stack:" "$project_dir/project.md" 2>/dev/null | head -1 | sed 's/tech_stack: *//')
    fi

    # Determine which plugins to disable based on tech_stack
    local disable_php="false"
    local disable_hack="false"
    local disable_backend="false"
    local disable_context7="false"

    case "$tech_stack" in
        *"Browser Extension"*|*"JavaScript"*|*"TypeScript"*|*"React"*)
            disable_php="true"
            disable_hack="true"
            disable_backend="true"
            # Context7 useful for JS/TS - keep enabled
            ;;
        *"Python"*)
            disable_php="true"
            disable_hack="true"
            disable_context7="true"
            ;;
        *"Go"*)
            disable_php="true"
            disable_hack="true"
            disable_context7="true"
            ;;
        *"PHP"*|*"Symfony"*)
            disable_hack="true"
            disable_context7="true"
            ;;
        *"Hack"*|*"HHVM"*)
            disable_php="true"
            disable_context7="true"
            ;;
    esac

    # Generate settings.local.json
    cat > "$settings_local" << EOF
{
  "enabledPlugins": {
    "php-lsp@claude-plugins-official": $( [ "$disable_php" = "true" ] && echo "false" || echo "true" ),
    "backend-development@claude-code-workflows": $( [ "$disable_backend" = "true" ] && echo "false" || echo "true" ),
    "backend-api-security@claude-code-workflows": $( [ "$disable_backend" = "true" ] && echo "false" || echo "true" ),
    "context7@claude-plugins-official": $( [ "$disable_context7" = "true" ] && echo "false" || echo "true" )
  }
}
EOF

    echo -e "  ${GREEN}✓${NC} Generated .claude/settings.local.json (tech: ${tech_stack:-unknown})"
}

sync_project() {
    local input="$1"
    if [ -z "$input" ]; then
        echo -e "${RED}Error: Project name or alias required${NC}"
        exit 1
    fi

    local project
    project=$(resolve_project "$input")
    local project_dir="$PROJECTS_DIR/$project"

    if [ ! -d "$project_dir" ]; then
        echo -e "${RED}Error: Project '$input' not found${NC}"
        exit 1
    fi

    if [ "$input" != "$project" ]; then
        echo -e "${BLUE}Syncing $project (from alias: $input)...${NC}"
    else
        echo -e "${BLUE}Syncing $project...${NC}"
    fi

    # For now, just verify files exist
    if [ -f "$project_dir/CLAUDE.md" ]; then
        echo -e "  ${GREEN}✓${NC} CLAUDE.md exists"
    else
        echo -e "  ${YELLOW}○${NC} CLAUDE.md missing"
    fi

    if [ -f "$project_dir/AGENTS.md" ]; then
        echo -e "  ${GREEN}✓${NC} AGENTS.md exists"
    else
        echo -e "  ${YELLOW}○${NC} AGENTS.md missing"
    fi
}

sync_all() {
    echo -e "${BLUE}Syncing all projects...${NC}"
    for dir in "$PROJECTS_DIR"/*/; do
        if [ -d "$dir" ] && [ -f "$dir/project.md" ]; then
            name=$(basename "$dir")
            sync_project "$name"
        fi
    done
}

new_project() {
    local target_path="$1"

    if [ -z "$target_path" ]; then
        echo -e "${RED}Error: Project path required${NC}"
        echo "Usage: make new-project p=<path>"
        echo ""
        echo "Examples:"
        echo "  make new-project p=../plugins/my-plugin"
        echo "  make new-project p=../services/payment-gateway"
        echo ""
        echo "Direct: $0 new-project <path>"
        exit 1
    fi

    # Resolve to absolute path
    local abs_path
    if [[ "$target_path" == /* ]]; then
        abs_path="$target_path"
    else
        abs_path="$(cd "$AI_ROOT" && cd "$target_path" 2>/dev/null && pwd)"
        if [ -z "$abs_path" ]; then
            echo -e "${RED}Error: Path does not exist: $target_path${NC}"
            exit 1
        fi
    fi

    if [ ! -d "$abs_path" ]; then
        echo -e "${RED}Error: Directory does not exist: $abs_path${NC}"
        exit 1
    fi

    # Extract project name (last component of path)
    local project_name=$(basename "$abs_path")

    # Calculate relative path from the framework root to target
    local rel_path=$(python3 -c "import os.path; print(os.path.relpath('$abs_path', '$AI_ROOT'))")

    # Check if project already exists
    local project_dir="$PROJECTS_DIR/$project_name"
    if [ -d "$project_dir" ]; then
        echo -e "${YELLOW}Project '$project_name' already exists in projects/${NC}"
        echo -e "Run: $0 setup $project_name"
        exit 0
    fi

    echo -e "${BLUE}Creating project: $project_name${NC}"
    echo -e "  Target: $abs_path"
    echo -e "  Relative path: $rel_path"

    # Create project directory
    mkdir -p "$project_dir"

    # Register the project using its canonical directory name.
    if ! project_in_registry "$project_name"; then
        {
            echo "  $project_name:"
            echo "    description: Add project description"
            echo "    aliases: []"
            echo ""
        } >> "$REGISTRY_FILE"
    fi

    # Detect tech stack from files
    local tech_stack="Unknown"
    if [ -f "$abs_path/composer.json" ]; then
        tech_stack="PHP"
        if grep -q "symfony" "$abs_path/composer.json" 2>/dev/null; then
            tech_stack="PHP, Symfony"
        fi
    elif [ -f "$abs_path/package.json" ]; then
        tech_stack="JavaScript/TypeScript"
    elif [ -f "$abs_path/manifest.json" ]; then
        tech_stack="Browser Extension (Manifest V3)"
    elif [ -f "$abs_path/requirements.txt" ] || [ -f "$abs_path/pyproject.toml" ]; then
        tech_stack="Python"
    elif [ -f "$abs_path/go.mod" ]; then
        tech_stack="Go"
    fi

    # Generate task prefix from name (uppercase, max 4 chars)
    local task_prefix=$(echo "$project_name" | tr '[:lower:]-' '[:upper:]_' | cut -c1-4)

    # Create project.md
    cat > "$project_dir/project.md" << EOF
---
name: $project_name
description: [Add project description]
tech_stack: $tech_stack
path: $rel_path
task_prefix: $task_prefix
base_branch: main
# deployment: deploy-required  # Uncomment if project needs deployment before testing (default: hot-reload)

includes:
  - global/naming-conventions.md
  - global/coding-standards.md
  - global/git-workflow.md
---

# $project_name

[Add project description and quick start commands]

## Quick Start

\`\`\`bash
# Add common commands here
\`\`\`

## Key Locations

| Purpose | Path |
|---------|------|
| Source | \`src/\` |
EOF

    # Create CLAUDE.md
    cat > "$project_dir/CLAUDE.md" << EOF
# $project_name

**Tech Stack:** $tech_stack

**After compact/long session:** Run \`/ws-refresh-context\` to restore full context (including \`../CLAUDE.md\` domain rules).

---

[Add project purpose/description]

---

## Knowledge Lookup

### Trace Lookup Order

When asked about business flows:
1. **First**: Check \`.ai/projects/$project_name/traces/\` (project-specific)
2. **Then**: Check \`.ai/knowledge/traces/\` (domain-wide)

| Project traces | Domain traces |
|----------------|---------------|
| Internal workflows specific to $project_name | Cross-project flows |
| Edge cases and special handling | General business processes |

### Documentation Mapping

| When asked about... | Read FIRST |
|---------------------|------------|
| Business flows for this project | \`.ai/projects/$project_name/traces/index.md\` |
| Cross-service flows | \`.ai/knowledge/traces/index.md\` |
| Architecture overview | \`.ai/knowledge/architecture/index.md\` |
| Domain terminology | \`.ai/knowledge/glossary.md\` |

**Behavior:**
- Questions about flows → check project traces first, then domain traces
- Only use Explore agent if knowledge base doesn't have the answer
EOF

    # Create AGENTS.md
    cat > "$project_dir/AGENTS.md" << EOF
# $project_name

Read .ai/BOOTSTRAP.md, then load this project's project.md and referenced files.

Project-specific instructions in this directory override shared framework defaults.
EOF

    # Create project traces directory with index
    mkdir -p "$project_dir/traces"
    cat > "$project_dir/traces/index.md" << EOF
# $project_name Traces

Project-specific traces for $project_name.

---

## Lookup Order

1. **First**: This directory (\`projects/$project_name/traces/\`)
2. **Then**: Domain-wide traces (\`knowledge/traces/\`)

---

## Project-Specific Traces

| Trace | Status | Description |
|-------|--------|-------------|
| _none yet_ | - | Add project-specific flows here |

---

## Relevant Domain Traces

Check \`knowledge/traces/index.md\` for domain-wide traces that may involve this project.

---

## Adding New Traces

For $project_name-specific flows:
\`\`\`bash
# Place in this directory
projects/$project_name/traces/my-flow.md
\`\`\`

For domain-wide flows (involving multiple services):
\`\`\`bash
# Place in shared knowledge
knowledge/traces/cross-service-flow.md
\`\`\`

See: [What is a Trace?](../../../knowledge/traces/what-is-trace.md)
EOF

    # Create project backlog directory with index
    mkdir -p "$project_dir/backlog"/{tech-debt,refactoring,improvements,bugs}
    cat > "$project_dir/backlog/_index.md" << EOF
# $project_name Backlog

Project-level backlog for technical debt, refactoring, and improvements.

---

## Categories

| Category | Path | Description |
|----------|------|-------------|
| Tech Debt | \`tech-debt/\` | Code that needs cleanup, deprecated APIs, workarounds |
| Refactoring | \`refactoring/\` | Structural changes, architecture improvements |
| Improvements | \`improvements/\` | Performance, DX, new capabilities |
| Bugs | \`bugs/\` | Known issues, not urgent |

---

## Priority Legend

| Priority | Meaning |
|----------|---------|
| **P0** | Blocking, do ASAP |
| **P1** | High, next sprint |
| **P2** | Medium, plan for it |
| **P3** | Low, when time allows |

---

## Current Items

_none yet_

---

## Adding Items

Create file in appropriate category:
\`\`\`bash
projects/$project_name/backlog/tech-debt/item-name.md
\`\`\`
EOF

    echo -e "  ${GREEN}✓${NC} Created projects/$project_name/project.md"
    echo -e "  ${GREEN}✓${NC} Created projects/$project_name/CLAUDE.md"
    echo -e "  ${GREEN}✓${NC} Created projects/$project_name/AGENTS.md"
    echo -e "  ${GREEN}✓${NC} Created projects/$project_name/traces/index.md"
    echo -e "  ${GREEN}✓${NC} Created projects/$project_name/backlog/"

    # Run setup
    echo ""
    setup_project "$project_name"

    echo ""
    echo -e "${GREEN}Done!${NC} Next steps:"
    echo -e "  1. Edit ${BLUE}projects/$project_name/project.md${NC} - add description"
    echo -e "  2. Edit ${BLUE}projects/$project_name/CLAUDE.md${NC} - add project-specific rules"
    echo -e "  3. Run ${BLUE}/ws-test-permissions${NC} in $project_name to verify setup"
}

new_task() {
    local task_slug="$1"
    local orchestrated="$2"  # "true" to create state.yaml

    if [ -z "$task_slug" ]; then
        echo -e "${RED}Error: Task slug required${NC}"
        echo "Usage: make new-task t=<slug> [o=true]"
        echo ""
        echo "Examples:"
        echo "  make new-task t=PROJ-456"
        echo "  make new-task t=PROJ-456 o=true    # orchestrated"
        echo "  make new-task t=fix-auth-bug"
        echo ""
        echo "Accepted formats: PROJ-456, MR-sample-backend-123, fix-auth-bug, spike-caching"
        echo ""
        echo "Direct: $0 new-task <slug> [orchestrated]"
        exit 1
    fi

    local task_dir="$AI_ROOT/tasks/$task_slug"

    if [ -d "$task_dir" ]; then
        echo -e "${YELLOW}Task directory already exists: $task_dir${NC}"
        exit 0
    fi

    mkdir -p "$task_dir"

    # Determine task type for template
    local task_type="ad-hoc"
    local related_info=""
    if [[ "$task_slug" =~ ^[A-Z]+-[0-9]+$ ]]; then
        task_type="jira"
        related_info="- JIRA: $task_slug"
    elif [[ "$task_slug" =~ ^MR- ]]; then
        task_type="merge-request"
        related_info="- MR: ${task_slug#MR-}"
    elif [[ "$task_slug" =~ ^spike- ]]; then
        task_type="spike"
        related_info="- Type: Research/Spike"
    fi

    # Create description.md from template
    cat > "$task_dir/description.md" << EOF
# Task: $task_slug

## Summary

[Brief description of what needs to be done]

## Requirements

- [ ] Requirement 1
- [ ] Requirement 2

## Acceptance Criteria

- [ ] Criterion 1
- [ ] Criterion 2

## Technical Notes

[Any technical details or considerations]

## Related

$related_info
EOF

    # Create progress.md (unified tracking file)
    cat > "$task_dir/progress.md" << EOF
# Progress: $task_slug

**Status:** ACTIVE
**Created:** $(date +%Y-%m-%d)
**Type:** $task_type

---

## Completed

- [ ] ...

## Current

- [ ] ...

## Remaining

- [ ] ...

---

## Log

### $(date +%Y-%m-%d)
- Task created
EOF

    # Create state.yaml if orchestrated
    if [ "$orchestrated" = "true" ]; then
        mkdir -p "$task_dir/subtasks"
        cat > "$task_dir/state.yaml" << EOF
# Orchestration state for $task_slug
# Run: /ws-orchestrate .ai/tasks/$task_slug

id: $task_slug
type: task
status: planning

# Subtasks with dependencies
# Add your subtasks here, then run /ws-orchestrate
subtasks:
  step-1:
    title: "[Define first step]"
    status: pending
    checkpoint: null
    depends_on: []

  step-2:
    title: "[Define second step]"
    status: pending
    checkpoint: null
    depends_on: [step-1]

# Session tracking (updated by orchestrator)
last_session:
  date: null
  tasks_completed: []

# When to stop and ask user
escalate_to_user:
  - checkpoint_fails_twice
  - all_completed
EOF
        echo -e "${GREEN}Created task directory: $task_dir${NC}"
        echo -e "  ${GREEN}✓${NC} description.md"
        echo -e "  ${GREEN}✓${NC} progress.md"
        echo -e "  ${GREEN}✓${NC} state.yaml (orchestration)"
        echo -e "  ${GREEN}✓${NC} subtasks/"
        echo ""
        echo -e "Next steps:"
        echo -e "  1. Edit ${BLUE}state.yaml${NC} — define subtasks"
        echo -e "  2. Run ${BLUE}/ws-orchestrate .ai/tasks/$task_slug${NC}"
    else
        echo -e "${GREEN}Created task directory: $task_dir${NC}"
        echo -e "  ${GREEN}✓${NC} description.md"
        echo -e "  ${GREEN}✓${NC} progress.md"
    fi
}

remove_project() {
    local input="$1"

    if [ -z "$input" ]; then
        echo -e "${RED}Error: Project name or alias required${NC}"
        echo "Usage: make rm p=<name-or-alias>"
        echo ""
        echo "Examples:"
        echo "  make rm p=sample-worker"
        echo "  make rm p=old-project"
        echo ""
        echo "Direct: $0 remove-project <name-or-alias>"
        exit 1
    fi

    local target="$input"
    local is_alias=false
    local is_orphan=false

    # Check if input is an orphan directory (exists but not in registry)
    local input_dir="$PROJECTS_DIR/$input"
    if [ -d "$input_dir" ] && ! project_in_registry "$input"; then
        # It's an orphan directory - delete it directly, don't resolve alias
        target="$input"
        is_orphan=true
    else
        # Not an orphan dir - resolve alias to canonical name
        target=$(resolve_project "$input")
        if [ "$input" != "$target" ]; then
            is_alias=true
        fi
        if ! project_in_registry "$target"; then
            is_orphan=true
        fi
    fi

    local project_dir="$PROJECTS_DIR/$target"

    # Check if directory exists
    if [ ! -d "$project_dir" ]; then
        if [ "$is_orphan" = true ]; then
            echo -e "${RED}Error: No directory found for '$input'${NC}"
            exit 1
        else
            echo -e "${YELLOW}Warning: Directory '$target' doesn't exist, only in registry${NC}"
        fi
    fi

    # Show what will happen
    echo -e "${BLUE}Project removal summary:${NC}"
    echo ""

    if [ "$is_alias" = true ]; then
        echo -e "  Input:      ${YELLOW}$input${NC} (alias)"
        echo -e "  Resolves to: ${GREEN}$target${NC}"
    else
        echo -e "  Project:    ${GREEN}$target${NC}"
    fi

    if [ "$is_orphan" = true ]; then
        echo -e "  Status:     ${YELLOW}Orphan${NC} (not in registry)"
    else
        local aliases=$(get_project_aliases "$target")
        if [ -n "$aliases" ] && [ "$aliases" != "[]" ]; then
            echo -e "  Aliases:    $aliases"
        fi
    fi

    echo ""
    echo -e "${YELLOW}Will delete:${NC}"
    if [ -d "$project_dir" ]; then
        echo -e "  - projects/$target/ ($(find "$project_dir" -type f | wc -l | tr -d ' ') files)"
    fi
    if [ "$is_orphan" = false ]; then
        echo -e "  - Entry from _registry.yaml"
    fi

    echo ""
    echo -e "${GREEN}Will NOT touch:${NC}"
    echo -e "  - <domain-root>/$target/ (actual project code)"
    echo ""

    # Confirm
    read -p "Proceed with removal? [y/N] " -n 1 -r
    echo ""

    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Aborted${NC}"
        exit 0
    fi

    # Execute removal
    echo ""

    # 1. Remove directory
    if [ -d "$project_dir" ]; then
        rm -rf "$project_dir"
        echo -e "  ${GREEN}✓${NC} Removed projects/$target/"
    fi

    # 2. Remove from registry (if present)
    if [ "$is_orphan" = false ] && [ -f "$REGISTRY_FILE" ]; then
        # Create temp file without the project entry
        local temp_file=$(mktemp)

        awk -v proj="$target" '
            BEGIN { skip=0 }
            /^  [a-z]/ {
                current = $1
                gsub(/:/, "", current)
                if (current == proj) {
                    skip = 1
                    next
                } else {
                    skip = 0
                }
            }
            skip && /^    / { next }
            { print }
        ' "$REGISTRY_FILE" > "$temp_file"

        mv "$temp_file" "$REGISTRY_FILE"
        echo -e "  ${GREEN}✓${NC} Removed from _registry.yaml"
    fi

    echo ""
    echo -e "${GREEN}Done!${NC}"
    echo -e "To re-add: $0 new-project <domain-root>/$target"
}

complete_task() {
    local task_slug="$1"

    if [ -z "$task_slug" ]; then
        echo -e "${RED}Error: Task slug required${NC}"
        echo "Usage: make complete t=<slug>"
        echo ""
        echo "Example: make complete t=PROJ-456"
        echo ""
        echo "Direct: $0 complete <slug>"
        exit 1
    fi

    local task_dir="$AI_ROOT/tasks/$task_slug"
    local progress_file="$task_dir/progress.md"

    if [ ! -d "$task_dir" ]; then
        echo -e "${RED}Error: Task not found: $task_slug${NC}"
        exit 1
    fi

    if [ ! -f "$progress_file" ]; then
        echo -e "${RED}Error: progress.md not found in $task_dir${NC}"
        exit 1
    fi

    # Update Status line in progress.md
    sed -i '' "s/^\*\*Status:\*\* .*/\*\*Status:\*\* COMPLETED/" "$progress_file"

    # Add Completed date after Created line if not exists
    if ! grep -q "^\*\*Completed:\*\*" "$progress_file"; then
        sed -i '' "/^\*\*Created:\*\*/a\\
\*\*Completed:\*\* $(date +%Y-%m-%d)" "$progress_file"
    else
        sed -i '' "s/^\*\*Completed:\*\* .*/\*\*Completed:\*\* $(date +%Y-%m-%d)/" "$progress_file"
    fi

    # Add completion log entry
    echo "" >> "$progress_file"
    echo "### $(date +%Y-%m-%d)" >> "$progress_file"
    echo "- Task marked as COMPLETED" >> "$progress_file"

    if [ ! -f "$task_dir/completed.md" ]; then
        echo -e "${YELLOW}Note: completed.md not found. Consider creating it with completion details.${NC}"
    fi

    echo -e "${GREEN}Marked as completed: $task_slug${NC}"
}

new_feature() {
    local feature_slug="$1"
    local orchestrated="$2"  # "true" to create state.yaml

    if [ -z "$feature_slug" ]; then
        echo -e "${RED}Error: Feature slug required${NC}"
        echo "Usage: make new-feature f=<slug> [o=true]"
        echo ""
        echo "Examples:"
        echo "  make new-feature f=payment-refunds"
        echo "  make new-feature f=payment-refunds o=true    # orchestrated"
        echo ""
        echo "Direct: $0 new-feature <slug> [orchestrated]"
        exit 1
    fi

    local feature_dir="$AI_ROOT/features/$feature_slug"

    if [ -d "$feature_dir" ]; then
        echo -e "${YELLOW}Feature directory already exists: $feature_dir${NC}"
        exit 0
    fi

    mkdir -p "$feature_dir/tasks"

    # Create description.md
    cat > "$feature_dir/description.md" << EOF
# $feature_slug

## Problem Statement

[What problem does this feature solve?]

## Goal

[What is the desired outcome?]

## Scope

### In Scope

- [ ] Item 1
- [ ] Item 2

### Out of Scope

- Item 1
- Item 2

## Success Criteria

1. Criterion 1
2. Criterion 2

## Technical Notes

[Any technical details or considerations]
EOF

    # Create progress.md (unified tracking file)
    cat > "$feature_dir/progress.md" << EOF
# Progress: $feature_slug

**Status:** PLANNING
**Created:** $(date +%Y-%m-%d)

---

## Completed

- [ ] ...

## Current

- [ ] ...

## Remaining

- [ ] ...

---

## Log

### $(date +%Y-%m-%d)
- Feature created
EOF

    # Create tasks/README.md
    cat > "$feature_dir/tasks/README.md" << EOF
# Tasks for $feature_slug

## Naming Convention

Use sequential numbering: \`${feature_slug}-1\`, \`${feature_slug}-2\`, etc.

Or use versioned approach: \`vs-1\`, \`vs-2\`, etc.

## Task Structure

Each task directory should contain:
- \`description.md\` — task requirements and acceptance criteria
- \`progress.md\` — implementation progress notes
EOF

    # Create state.yaml if orchestrated
    if [ "$orchestrated" = "true" ]; then
        cat > "$feature_dir/state.yaml" << EOF
# Orchestration state for $feature_slug
# Run: /ws-orchestrate .ai/features/$feature_slug

id: $feature_slug
type: feature
status: planning
current_task: null

# Optional: Git branching strategy
git:
  feature_branch: feature/$feature_slug
  base_branch: main
  task_branch_pattern: "feature/$feature_slug/{task_id}"
  mr_target: feature/$feature_slug

# Optional: Phase grouping for progress bars
phases:
  1:
    name: "Phase 1"
    tasks: [vs-1, vs-2]
  2:
    name: "Phase 2"
    tasks: [vs-3, vs-4]

# Subtasks with dependencies
subtasks:
  vs-1:
    title: "[Define first task]"
    status: pending
    checkpoint: null
    depends_on: []

  vs-2:
    title: "[Define second task]"
    status: pending
    checkpoint: null
    depends_on: [vs-1]

  vs-3:
    title: "[Define third task]"
    status: pending
    checkpoint: null
    depends_on: [vs-2]

  vs-4:
    title: "[Define fourth task]"
    status: pending
    checkpoint: null
    depends_on: [vs-2]  # vs-3 and vs-4 can run in parallel

# Session tracking (updated by orchestrator)
last_session:
  date: null
  tasks_completed: []

# When to stop and ask user
escalate_to_user:
  - checkpoint_fails_twice
  - phase_completed
  - all_completed
EOF
        echo -e "${GREEN}Created feature directory: $feature_dir${NC}"
        echo -e "  ${GREEN}✓${NC} description.md"
        echo -e "  ${GREEN}✓${NC} progress.md"
        echo -e "  ${GREEN}✓${NC} tasks/README.md"
        echo -e "  ${GREEN}✓${NC} state.yaml (orchestration)"
        echo ""
        echo -e "Next steps:"
        echo -e "  1. Edit ${BLUE}state.yaml${NC} — define subtasks and phases"
        echo -e "  2. Run ${BLUE}/ws-orchestrate .ai/features/$feature_slug${NC}"
    else
        echo -e "${GREEN}Created feature directory: $feature_dir${NC}"
        echo -e "  ${GREEN}✓${NC} description.md"
        echo -e "  ${GREEN}✓${NC} progress.md"
        echo -e "  ${GREEN}✓${NC} tasks/README.md"
        echo ""
        echo -e "Next steps:"
        echo -e "  1. Edit ${BLUE}features/$feature_slug/description.md${NC}"
        echo -e "  2. Create tasks: ${BLUE}make new-feature-task f=$feature_slug t=1${NC}"
    fi
}

complete_feature() {
    local feature_slug="$1"

    if [ -z "$feature_slug" ]; then
        echo -e "${RED}Error: Feature slug required${NC}"
        echo "Usage: make complete-feature f=<slug>"
        echo ""
        echo "Example: make complete-feature f=payment-refunds"
        echo ""
        echo "Direct: $0 complete-feature <slug>"
        exit 1
    fi

    local feature_dir="$AI_ROOT/features/$feature_slug"
    local progress_file="$feature_dir/progress.md"

    if [ ! -d "$feature_dir" ]; then
        echo -e "${RED}Error: Feature not found: $feature_slug${NC}"
        exit 1
    fi

    if [ ! -f "$progress_file" ]; then
        echo -e "${RED}Error: progress.md not found in $feature_dir${NC}"
        exit 1
    fi

    # Update Status line in progress.md
    sed -i '' "s/^\*\*Status:\*\* .*/\*\*Status:\*\* COMPLETED/" "$progress_file"

    # Add Completed date after Created line if not exists
    if ! grep -q "^\*\*Completed:\*\*" "$progress_file"; then
        sed -i '' "/^\*\*Created:\*\*/a\\
\*\*Completed:\*\* $(date +%Y-%m-%d)" "$progress_file"
    else
        sed -i '' "s/^\*\*Completed:\*\* .*/\*\*Completed:\*\* $(date +%Y-%m-%d)/" "$progress_file"
    fi

    # Add completion log entry
    echo "" >> "$progress_file"
    echo "### $(date +%Y-%m-%d)" >> "$progress_file"
    echo "- Feature marked as COMPLETED" >> "$progress_file"

    echo -e "${GREEN}Marked feature as completed: $feature_slug${NC}"
}

new_feature_task() {
    local feature_slug="$1"
    local task_id="$2"

    if [ -z "$feature_slug" ] || [ -z "$task_id" ]; then
        echo -e "${RED}Error: Feature slug and task ID required${NC}"
        echo "Usage: make new-feature-task f=<feature> t=<task-id>"
        echo ""
        echo "Examples:"
        echo "  make new-feature-task f=payment-refunds t=1"
        echo "  make new-feature-task f=payment-refunds t=vs-1"
        echo ""
        echo "Direct: $0 new-feature-task <feature> <task-id>"
        exit 1
    fi

    local feature_dir="$AI_ROOT/features/$feature_slug"

    if [ ! -d "$feature_dir" ]; then
        echo -e "${RED}Error: Feature not found: $feature_slug${NC}"
        echo "Create it first: make new-feature f=$feature_slug"
        exit 1
    fi

    # Determine task slug format
    local task_slug
    if [[ "$task_id" =~ ^[0-9]+$ ]]; then
        task_slug="${feature_slug}-${task_id}"
    else
        task_slug="$task_id"
    fi

    local task_dir="$feature_dir/tasks/$task_slug"

    if [ -d "$task_dir" ]; then
        echo -e "${YELLOW}Task directory already exists: $task_dir${NC}"
        exit 0
    fi

    mkdir -p "$task_dir"

    # Create description.md
    cat > "$task_dir/description.md" << EOF
# Task: $task_slug

Feature: $feature_slug

## Summary

[Brief description of what needs to be done]

## Requirements

- [ ] Requirement 1
- [ ] Requirement 2

## Acceptance Criteria

- [ ] Criterion 1
- [ ] Criterion 2

## Technical Notes

[Any technical details or considerations]
EOF

    echo -e "${GREEN}Created feature task: $task_dir${NC}"
    echo -e "  ${GREEN}✓${NC} description.md"
}

status() {
    echo -e "${BLUE}Agentic Domain Workspace Status${NC}"
    echo ""
    echo -e "Root: ${GREEN}$AI_ROOT${NC}"
    echo ""

    # Count files
    local global_count=$(ls -1 "$AI_ROOT/global"/*.md 2>/dev/null | wc -l | tr -d ' ')
    local agent_count=$(find "$AI_ROOT/agents" -name "*.md" 2>/dev/null | wc -l | tr -d ' ')
    local task_count=$(find "$AI_ROOT/tasks" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')

    echo "Global rules: $global_count"
    echo "Agents: $agent_count"
    echo "Tasks: $task_count"
    echo ""

    list_projects
}

# Main
case "${1:-}" in
    init-domain)
        init_domain
        ;;
    list-projects)
        list_projects
        ;;
    setup)
        setup_project "${2:-}"
        ;;
    sync)
        sync_project "${2:-}"
        ;;
    sync-all)
        sync_all
        ;;
    new-project)
        new_project "${2:-}"
        ;;
    remove-project)
        remove_project "${2:-}"
        ;;
    new-task)
        new_task "${2:-}" "${3:-}"
        ;;
    complete)
        complete_task "${2:-}"
        ;;
    new-feature)
        new_feature "${2:-}" "${3:-}"
        ;;
    complete-feature)
        complete_feature "${2:-}"
        ;;
    new-feature-task)
        new_feature_task "${2:-}" "${3:-}"
        ;;
    status)
        status
        ;;
    help|--help|-h|"")
        usage
        ;;
    *)
        echo -e "${RED}Unknown command: $1${NC}"
        usage
        exit 1
        ;;
esac
