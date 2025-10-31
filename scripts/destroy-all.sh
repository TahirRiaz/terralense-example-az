#!/bin/bash
# Destroy all projects in reverse order

set -e

echo "============================================"
echo "Terralense Azure Demo - Full Teardown"
echo "============================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${RED}WARNING: This will destroy all infrastructure!${NC}"
echo ""

# Confirmation
read -p "Are you sure you want to destroy everything? (type 'destroy' to confirm): " CONFIRM
if [ "${CONFIRM}" != "destroy" ]; then
    echo "Destruction cancelled"
    exit 0
fi

echo ""

# Function to destroy a project
destroy_project() {
    local project_dir=$1
    local project_name=$2

    echo "============================================"
    echo -e "${YELLOW}Destroying: ${project_name}${NC}"
    echo "============================================"
    echo ""

    cd "${project_dir}"

    # Check if initialized
    if [ ! -d ".terraform" ]; then
        echo -e "${YELLOW}Project not initialized, skipping${NC}"
        cd - > /dev/null
        return
    fi

    # Destroy
    echo "Running terraform destroy..."
    terraform destroy -auto-approve

    echo ""
    echo -e "${GREEN}✓ ${project_name} destroyed${NC}"
    echo ""

    cd - > /dev/null
}

# Destroy in reverse order
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BASE_DIR="$(dirname "${SCRIPT_DIR}")"

destroy_project "${BASE_DIR}/projects/04-application" "Application Layer"
destroy_project "${BASE_DIR}/projects/03-platform" "Platform Layer"
destroy_project "${BASE_DIR}/projects/02-monitoring" "Monitoring Layer"
destroy_project "${BASE_DIR}/projects/01-foundation" "Foundation Layer"

echo ""
echo "============================================"
echo -e "${GREEN}All projects destroyed successfully!${NC}"
echo "============================================"
