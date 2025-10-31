#!/bin/bash
# Format all Terraform files

set -e

echo "============================================"
echo "Formatting Terraform Files"
echo "============================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Format all Terraform files recursively
echo -e "${YELLOW}Running terraform fmt -recursive...${NC}"
terraform fmt -recursive .

echo ""
echo -e "${GREEN}✓ All files formatted successfully!${NC}"
echo ""
echo "Files changed:"
git diff --name-only | grep '\.tf$' || echo "No changes"
