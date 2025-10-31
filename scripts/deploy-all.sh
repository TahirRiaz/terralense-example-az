#!/bin/bash
# Deploy all projects in order

set -e

echo "============================================"
echo "Terralense Azure Demo - Full Deployment"
echo "============================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo "Checking prerequisites..."

# Check Azure CLI
if ! command -v az &> /dev/null; then
    echo -e "${RED}✗ Azure CLI is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓${NC} Azure CLI found"

# Check Terraform
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}✗ Terraform is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓${NC} Terraform found ($(terraform version | head -n1))"

# Check Azure login
if ! az account show &> /dev/null; then
    echo -e "${RED}✗ Not logged in to Azure${NC}"
    echo "Please run: az login"
    exit 1
fi
echo -e "${GREEN}✓${NC} Logged in to Azure"

SUBSCRIPTION=$(az account show --query name -o tsv)
echo "Subscription: ${SUBSCRIPTION}"
echo ""

# Confirmation
read -p "Deploy to this subscription? (yes/no): " CONFIRM
if [ "${CONFIRM}" != "yes" ]; then
    echo "Deployment cancelled"
    exit 0
fi

echo ""

# Function to deploy a project
deploy_project() {
    local project_dir=$1
    local project_name=$2

    echo "============================================"
    echo -e "${YELLOW}Deploying: ${project_name}${NC}"
    echo "============================================"
    echo ""

    cd "${project_dir}"

    # Check for tfvars file
    if [ ! -f "terraform.tfvars" ]; then
        echo -e "${RED}✗ terraform.tfvars not found${NC}"
        echo "Please copy terraform.tfvars.example to terraform.tfvars and configure it"
        exit 1
    fi

    # Initialize
    echo "Running terraform init..."
    terraform init

    # Plan
    echo ""
    echo "Running terraform plan..."
    terraform plan -out=tfplan

    # Ask for confirmation
    read -p "Apply this plan? (yes/no): " APPLY
    if [ "${APPLY}" != "yes" ]; then
        echo "Skipping ${project_name}"
        cd - > /dev/null
        return
    fi

    # Apply
    echo ""
    echo "Running terraform apply..."
    terraform apply tfplan

    # Clean up plan file
    rm -f tfplan

    echo ""
    echo -e "${GREEN}✓ ${project_name} deployed successfully${NC}"
    echo ""

    cd - > /dev/null
}

# Deploy in order
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BASE_DIR="$(dirname "${SCRIPT_DIR}")"

deploy_project "${BASE_DIR}/projects/01-foundation" "Foundation Layer"

# Get storage account name from foundation output
cd "${BASE_DIR}/projects/01-foundation"
TF_STATE_STORAGE=$(terraform output -raw tfstate_storage_account_name)
cd - > /dev/null

echo ""
echo "Storage account for Terraform state: ${TF_STATE_STORAGE}"
echo "Update this in other projects' terraform.tfvars files"
echo ""

read -p "Have you updated the tfstate_storage_account_name in other projects? (yes/no): " UPDATED
if [ "${UPDATED}" != "yes" ]; then
    echo "Please update terraform.tfvars files before continuing"
    exit 0
fi

deploy_project "${BASE_DIR}/projects/02-monitoring" "Monitoring Layer"
deploy_project "${BASE_DIR}/projects/03-platform" "Platform Layer"
deploy_project "${BASE_DIR}/projects/04-application" "Application Layer"

echo ""
echo "============================================"
echo -e "${GREEN}All projects deployed successfully!${NC}"
echo "============================================"
echo ""

# Show key outputs
echo "Key Information:"
echo ""

cd "${BASE_DIR}/projects/03-platform"
echo "AKS Cluster:"
echo "  Command: $(terraform output -raw get_credentials_command)"
echo ""

cd "${BASE_DIR}/projects/04-application"
echo "Application URL:"
echo "  URL: $(terraform output -raw app_service_url)"
echo ""

echo "============================================"
