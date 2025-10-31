# Deployment Guide

This guide provides detailed instructions for deploying the Terralense Azure Demo infrastructure.

## Prerequisites

### Required Tools

1. **Azure CLI** (version 2.40.0 or later)
   ```bash
   # Install Azure CLI
   # macOS
   brew install azure-cli

   # Windows
   # Download from https://aka.ms/installazurecliwindows

   # Linux
   curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

   # Verify installation
   az --version
   ```

2. **Terraform** (version 1.5.0 or later)
   ```bash
   # Install Terraform
   # macOS
   brew tap hashicorp/tap
   brew install hashicorp/tap/terraform

   # Windows
   # Download from https://www.terraform.io/downloads

   # Linux
   # Follow instructions at https://learn.hashicorp.com/tutorials/terraform/install-cli

   # Verify installation
   terraform version
   ```

3. **kubectl** (for AKS management)
   ```bash
   # Install kubectl
   az aks install-cli

   # Verify installation
   kubectl version --client
   ```

### Azure Subscription Setup

1. **Login to Azure**
   ```bash
   az login
   ```

2. **Set Active Subscription**
   ```bash
   # List subscriptions
   az account list --output table

   # Set active subscription
   az account set --subscription "<subscription-id>"

   # Verify
   az account show
   ```

3. **Register Required Resource Providers**
   ```bash
   az provider register --namespace Microsoft.ContainerRegistry
   az provider register --namespace Microsoft.ContainerService
   az provider register --namespace Microsoft.DBforPostgreSQL
   az provider register --namespace Microsoft.KeyVault
   az provider register --namespace Microsoft.OperationalInsights
   az provider register --namespace Microsoft.Web

   # Check registration status
   az provider list --query "[?registrationState=='Registering']" --output table
   ```

## Deployment Steps

### Option 1: Automated Deployment

Use the provided script to deploy all layers automatically:

```bash
# Make scripts executable (Linux/macOS)
chmod +x scripts/*.sh

# Run deployment script
./scripts/deploy-all.sh
```

The script will:
1. Check prerequisites
2. Deploy each layer in order
3. Prompt for confirmation at each step
4. Display connection information

### Option 2: Manual Deployment

Deploy each layer manually for more control:

#### Step 1: Foundation Layer

```bash
cd projects/01-foundation

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
# At minimum, review:
# - project_name
# - environment
# - location
nano terraform.tfvars

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Save the storage account name
export TF_STATE_STORAGE=$(terraform output -raw tfstate_storage_account_name)
echo $TF_STATE_STORAGE

# Return to root
cd ../..
```

#### Step 2: Monitoring Layer

```bash
cd projects/02-monitoring

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars
# IMPORTANT: Set tfstate_storage_account_name to the value from foundation
nano terraform.tfvars

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Return to root
cd ../..
```

#### Step 3: Platform Layer

```bash
cd projects/03-platform

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars
# IMPORTANT: Set tfstate_storage_account_name to the value from foundation
nano terraform.tfvars

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration (this takes 10-15 minutes for AKS)
terraform apply

# Get AKS credentials
az aks get-credentials \
  --resource-group $(terraform output -raw resource_group_name) \
  --name $(terraform output -raw aks_cluster_name)

# Verify AKS connection
kubectl get nodes
kubectl get pods --all-namespaces

# Return to root
cd ../..
```

#### Step 4: Application Layer

```bash
cd projects/04-application

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars
# IMPORTANT: Set tfstate_storage_account_name to the value from foundation
nano terraform.tfvars

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Get application URL
terraform output app_service_url

# Test the application
curl $(terraform output -raw app_service_url)/health

# Return to root
cd ../..
```

## Post-Deployment

### Verify Deployment

1. **Check Azure Portal**
   - Navigate to [Azure Portal](https://portal.azure.com)
   - Review resource groups
   - Check all resources are created

2. **Test AKS Cluster**
   ```bash
   kubectl get nodes
   kubectl cluster-info
   ```

3. **Test Application**
   ```bash
   cd projects/04-application
   curl $(terraform output -raw app_service_url)/health
   ```

4. **Check Monitoring**
   - Navigate to Log Analytics workspace in Azure Portal
   - Run sample queries
   - Check Application Insights

### Access Resources

#### AKS Dashboard

```bash
# Start the Kubernetes dashboard
kubectl proxy

# In another terminal, get the dashboard token
kubectl -n kube-system describe secret $(kubectl -n kube-system get secret | grep admin-user | awk '{print $1}')

# Open dashboard
# http://localhost:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/
```

#### Azure Portal Dashboard

1. Navigate to Azure Portal
2. Go to Monitoring Resource Group
3. Open the created dashboard

#### Application Insights

1. Navigate to Application Insights resource
2. Explore Live Metrics, Performance, Failures

#### Key Vault Secrets

```bash
cd projects/03-platform
KV_NAME=$(terraform output -raw key_vault_name)

# List secrets
az keyvault secret list --vault-name $KV_NAME

# Get database password
az keyvault secret show --vault-name $KV_NAME --name postgres-admin-password
```

## Configuration Options

### Network Configuration

Modify in `projects/01-foundation/terraform.tfvars`:

```hcl
vnet_address_space   = "10.0.0.0/16"  # VNet CIDR
subnet_aks           = "10.0.0.0/20"   # AKS subnet
subnet_app_services  = "10.0.16.0/24"  # App Services subnet
subnet_database      = "10.0.17.0/24"  # Database subnet
```

### AKS Configuration

Modify in `projects/03-platform/terraform.tfvars`:

```hcl
aks_sku_tier       = "Standard"        # Free, Standard, or Premium
aks_node_size      = "Standard_D2s_v3" # VM size
aks_node_count     = 2                 # Initial node count
aks_min_node_count = 2                 # Min nodes for autoscaling
aks_max_node_count = 5                 # Max nodes for autoscaling
```

### Database Configuration

Modify in `projects/04-application/terraform.tfvars`:

```hcl
postgres_version   = "15"                  # PostgreSQL version
postgres_sku_name  = "B_Standard_B1ms"     # SKU
postgres_storage_mb = 32768                # 32GB
```

### App Service Configuration

Modify in `projects/04-application/terraform.tfvars`:

```hcl
app_service_sku       = "B2"    # Basic, Standard, Premium
app_service_always_on = true    # Keep app always running
```

## Troubleshooting

### Common Issues

#### 1. Resource Provider Not Registered

**Error**: `The subscription is not registered to use namespace 'Microsoft.XXX'`

**Solution**:
```bash
az provider register --namespace Microsoft.XXX
```

#### 2. Name Already Exists

**Error**: `A resource with the ID "/subscriptions/.../resourceGroups/..." already exists`

**Solution**:
- Change `project_name` or `environment` in terraform.tfvars
- Or clean up existing resources

#### 3. Insufficient Permissions

**Error**: `The client does not have authorization to perform action`

**Solution**:
- Ensure you have Contributor role or higher
- Check with: `az role assignment list --assignee $(az account show --query user.name -o tsv)`

#### 4. AKS Deployment Timeout

**Error**: Timeout waiting for AKS cluster

**Solution**:
- AKS deployment can take 15-20 minutes
- Increase timeout: `terraform apply -refresh=false -parallelism=1`
- Check Azure Portal for any issues

#### 5. Remote State Issues

**Error**: `Error loading state: AccessDenied`

**Solution**:
- Ensure `tfstate_storage_account_name` is correct in terraform.tfvars
- Check storage account access permissions

### Validation

Run validation before deployment:

```bash
# Validate all projects
./scripts/validate-all.sh

# Format check
./scripts/format-all.sh

# Security scan
./scripts/security-scan.sh
```

### Getting Help

1. Check [GitHub Issues](https://github.com/your-org/terralense-example-az/issues)
2. Review Terraform error messages carefully
3. Check Azure Portal for resource status
4. Enable debug logging:
   ```bash
   export TF_LOG=DEBUG
   terraform apply
   ```

## Cleanup

### Option 1: Automated Cleanup

```bash
./scripts/destroy-all.sh
```

### Option 2: Manual Cleanup

Destroy in reverse order:

```bash
# Application Layer
cd projects/04-application
terraform destroy

# Platform Layer
cd ../03-platform
terraform destroy

# Monitoring Layer
cd ../02-monitoring
terraform destroy

# Foundation Layer
cd ../01-foundation
terraform destroy
```

### Verify Cleanup

```bash
# List resource groups
az group list --query "[?contains(name, 'terralense')].name" -o table

# Delete any remaining resources
az group delete --name <resource-group-name> --yes --no-wait
```

## Cost Management

### Monitor Costs

```bash
# View cost analysis in Azure Portal
az consumption usage list --query "[].{Name:name.value, Cost:pretaxCost}" -o table

# Set up budget alerts
az consumption budget create \
  --budget-name terralense-demo-budget \
  --amount 300 \
  --time-grain Monthly
```

### Cost Optimization

1. **Use lower SKUs for testing**
   - AKS: Free tier for non-production
   - Database: B-series for development
   - App Service: B1 or B2 for testing

2. **Stop resources when not in use**
   ```bash
   # Stop App Service
   az webapp stop --name <app-name> --resource-group <rg-name>

   # Stop AKS nodes (scale to 0)
   az aks scale --name <aks-name> --resource-group <rg-name> --node-count 0
   ```

3. **Use auto-shutdown for development**
   - Configure in Azure Portal for VMs
   - Use AKS node auto-scaling

## Next Steps

After deployment:

1. **Configure Application**
   - Deploy sample application to AKS
   - Configure App Service with your code
   - Set up CI/CD pipelines

2. **Configure Monitoring**
   - Set up custom alerts
   - Configure log queries
   - Create custom dashboards

3. **Enhance Security**
   - Enable Azure AD integration
   - Configure network policies
   - Set up Azure Firewall

4. **Optimize Performance**
   - Configure CDN
   - Enable caching
   - Optimize database queries

5. **Analyze with Terralense**
   ```bash
   terralense analyze --path .
   terralense graph --output architecture.png
   terralense report --format html
   ```
