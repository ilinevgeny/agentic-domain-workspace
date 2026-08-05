#!/bin/bash
# generate-configs.sh — Generate machine-specific configs from templates
#
# Reads workspace.env and substitutes placeholders in all *.tmpl files.
# Placeholders: {{DOMAIN_ROOT}}, {{FRAMEWORK_ROOT}}, {{AI_WORKSPACE}}, {{DOMAIN_NAME}}, {{USERNAME}}, {{ADDITIONAL_DIRS_JSON}}
#
# Usage:
#   ./bin/generate-configs.sh          # generate all
#   ./bin/generate-configs.sh --check  # dry-run: show what would be generated

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
AI_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$AI_ROOT/workspace.env"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# --- Load workspace.env ---
if [[ ! -f "$ENV_FILE" ]]; then
    echo -e "${RED}Error: workspace.env not found at $ENV_FILE${NC}"
    echo "Run: make bootstrap"
    exit 1
fi

source "$ENV_FILE"

# Validate required variables
for var in DOMAIN_ROOT AI_WORKSPACE USERNAME; do
    if [[ -z "${!var:-}" ]]; then
        echo -e "${RED}Error: $var is not set in workspace.env${NC}"
        exit 1
    fi
done

# --- Build ADDITIONAL_DIRS_JSON ---
# Convert CSV like "/a,/b,/c" into JSON array entries with proper indentation.
# Uses python3 for reliable multi-line generation (macOS sed can't handle newlines).
ADDITIONAL_DIRS_JSON=$(python3 -c "
dirs = '${ADDITIONAL_DIRS:-$DOMAIN_ROOT}'.split(',')
dirs = [d.strip() for d in dirs if d.strip()]
lines = ['\"{}\"'.format(d) for d in dirs]
print(',\n      '.join(lines))
")

# --- Check mode ---
CHECK_MODE=false
if [[ "${1:-}" == "--check" ]]; then
    CHECK_MODE=true
    echo -e "${BLUE}=== Dry run: checking templates ===${NC}"
    echo ""
fi

# --- Process templates ---
generated=0
errors=0

while IFS= read -r -d '' tmpl_file; do
    # Output file = template without .tmpl suffix
    output_file="${tmpl_file%.tmpl}"
    rel_tmpl=$(python3 -c "import os.path; print(os.path.relpath('$tmpl_file', '$AI_ROOT'))")
    rel_out=$(python3 -c "import os.path; print(os.path.relpath('$output_file', '$AI_ROOT'))")

    if $CHECK_MODE; then
        echo -e "  ${BLUE}$rel_tmpl${NC} -> ${GREEN}$rel_out${NC}"
        ((generated++))
        continue
    fi

    # Perform substitution using python3 (macOS sed can't handle multi-line replacements)
    if python3 -c "
import sys
with open('$tmpl_file', 'r') as f:
    content = f.read()
content = content.replace('{{DOMAIN_ROOT}}', '''$DOMAIN_ROOT''')
content = content.replace('{{FRAMEWORK_ROOT}}', '''$AI_WORKSPACE''')
content = content.replace('{{AI_WORKSPACE}}', '''$AI_WORKSPACE''')
content = content.replace('{{DOMAIN_NAME}}', '''$(basename "$DOMAIN_ROOT")''')
content = content.replace('{{USERNAME}}', '''$USERNAME''')
content = content.replace('{{ADDITIONAL_DIRS_JSON}}', '''$ADDITIONAL_DIRS_JSON''')
with open('$output_file', 'w') as f:
    f.write(content)
"; then
        echo -e "  ${GREEN}✓${NC} $rel_out"
        ((generated++))
    else
        echo -e "  ${RED}✗${NC} $rel_out"
        ((errors++))
    fi
done < <(find "$AI_ROOT" -name '*.tmpl' \
    -not -path '*/.git/*' \
    -not -path '*/node_modules/*' \
    -not -path '*/.venv/*' \
    -not -path '*/venv/*' \
    -not -path '*/__pycache__/*' \
    -not -path '*/vendor/*' \
    -not -path '*/dist/*' \
    -not -path '*/build/*' \
    -print0)

echo ""
if $CHECK_MODE; then
    echo -e "${BLUE}Found $generated template(s)${NC}"
else
    echo -e "${GREEN}Generated $generated file(s)${NC}"
    if [[ $errors -gt 0 ]]; then
        echo -e "${RED}Errors: $errors${NC}"
        exit 1
    fi
fi
