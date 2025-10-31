#!/bin/bash
# Validate all Terraform projects and modules

set -e

echo "============================================"
echo "Validating Terraform Configuration"
echo "============================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Track failures
FAILED=0

# Function to validate a directory
validate_directory() {
    local dir=$1
    local name=$2

    echo -e "${YELLOW}Validating: ${name}${NC}"
    echo "Directory: ${dir}"

    # Check format
    if terraform fmt -check "${dir}" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} Format check passed"
    else
        echo -e "${RED}✗${NC} Format check failed"
        FAILED=1
    fi

    # Initialize (without backend)
    if (cd "${dir}" && terraform init -backend=false > /dev/null 2>&1); then
        echo -e "${GREEN}✓${NC} Initialization passed"
    else
        echo -e "${RED}✗${NC} Initialization failed"
        FAILED=1
        return
    fi

    # Validate
    if (cd "${dir}" && terraform validate > /dev/null 2>&1); then
        echo -e "${GREEN}✓${NC} Validation passed"
    else
        echo -e "${RED}✗${NC} Validation failed"
        FAILED=1
    fi

    echo ""
}

# Validate projects
echo "=== Validating Projects ==="
echo ""

for project in projects/*/; do
    if [ -d "${project}" ]; then
        project_name=$(basename "${project}")
        validate_directory "${project}" "Project: ${project_name}"
    fi
done

# Validate modules
echo "=== Validating Modules ==="
echo ""

for module in modules/*/; do
    if [ -d "${module}" ]; then
        module_name=$(basename "${module}")
        validate_directory "${module}" "Module: ${module_name}"
    fi
done

# Summary
echo "============================================"
if [ ${FAILED} -eq 0 ]; then
    echo -e "${GREEN}All validations passed!${NC}"
    exit 0
else
    echo -e "${RED}Some validations failed!${NC}"
    exit 1
fi
