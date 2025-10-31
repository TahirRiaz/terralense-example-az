#!/bin/bash
# Run security scans on Terraform code

set -e

echo "============================================"
echo "Security Scanning"
echo "============================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check for tfsec
if ! command -v tfsec &> /dev/null; then
    echo -e "${YELLOW}tfsec is not installed${NC}"
    echo "Install it from: https://github.com/aquasecurity/tfsec"
    echo ""
    echo "Quick install:"
    echo "  # macOS"
    echo "  brew install tfsec"
    echo ""
    echo "  # Linux"
    echo "  curl -s https://raw.githubusercontent.com/aquasecurity/tfsec/master/scripts/install_linux.sh | bash"
    echo ""
    exit 1
fi

echo -e "${GREEN}✓${NC} tfsec found ($(tfsec --version))"
echo ""

# Run tfsec
echo "Running tfsec security scan..."
echo ""

if tfsec . --soft-fail; then
    echo ""
    echo -e "${GREEN}✓ Security scan completed${NC}"
else
    echo ""
    echo -e "${YELLOW}⚠ Security issues found (soft-fail mode)${NC}"
fi

echo ""
echo "For detailed report, run:"
echo "  tfsec . --format html > security-report.html"
