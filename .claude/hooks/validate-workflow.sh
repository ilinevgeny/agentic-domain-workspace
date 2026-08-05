#!/bin/bash

# Workflow Validation Hook for Claude Code
# Runs before commits to ensure workflow compliance

set -e

AI_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TASKS_DIR="$AI_ROOT/tasks"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Get current branch
BRANCH=$(git branch --show-current 2>/dev/null || echo "")

# Check if this is a task branch
if [[ "$BRANCH" =~ ^([A-Z]+-[0-9]+) ]]; then
    TASK_ID="${BASH_REMATCH[1]}"
    TASK_DIR="$TASKS_DIR/$TASK_ID"

    echo -e "${YELLOW}Validating workflow for task: $TASK_ID${NC}"

    # Check task directory exists
    if [ ! -d "$TASK_DIR" ]; then
        echo -e "${RED}❌ Task directory not found: $TASK_DIR${NC}"
        echo -e "${YELLOW}Run: ./bin/ai-workspace.sh new-task $TASK_ID${NC}"
        exit 1
    fi

    # Check description.md exists
    if [ ! -f "$TASK_DIR/description.md" ]; then
        echo -e "${RED}❌ Missing: description.md${NC}"
        exit 1
    fi

    # Check status.md exists
    if [ ! -f "$TASK_DIR/status.md" ]; then
        echo -e "${RED}❌ Missing: status.md${NC}"
        exit 1
    fi

    # Check progress.md exists (warning only)
    if [ ! -f "$TASK_DIR/progress.md" ]; then
        echo -e "${YELLOW}⚠️  Warning: progress.md not found${NC}"
        echo -e "${YELLOW}   Consider creating it to track progress${NC}"
    else
        # Check if progress.md was updated recently (within last hour)
        PROGRESS_MTIME=$(stat -f %m "$TASK_DIR/progress.md" 2>/dev/null || stat -c %Y "$TASK_DIR/progress.md" 2>/dev/null)
        NOW=$(date +%s)
        DIFF=$((NOW - PROGRESS_MTIME))

        if [ $DIFF -gt 3600 ]; then
            echo -e "${YELLOW}⚠️  Warning: progress.md not updated in over an hour${NC}"
        else
            echo -e "${GREEN}✓ progress.md recently updated${NC}"
        fi
    fi

    echo -e "${GREEN}✓ Workflow validation passed${NC}"
else
    # Not a task branch - skip validation
    echo -e "${GREEN}✓ Not a task branch - skipping workflow validation${NC}"
fi

exit 0
