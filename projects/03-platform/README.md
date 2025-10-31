# Platform Layer

This project deploys the core platform services including container orchestration, registry, and secrets management.

## Purpose

The platform layer provides:
- Azure Kubernetes Service (AKS) cluster
- Azure Container Registry (ACR)
- Azure Key Vault for secrets management
- Integration between AKS and ACR

## Resources Created

- **AKS Cluster**: Managed Kubernetes cluster with:
  - Auto-scaling enabled (2-5 nodes)
  - Azure CNI networking
  - Azure AD integration
  - Log Analytics integration
  - Key Vault secrets provider
- **Azure Container Registry**: For storing container images
- **Key Vault**: For managing secrets, keys, and certificates
- **IAM Roles**: AKS service principal permissions

## Dependencies

- **Foundation Layer** (01-foundation): Network, subnets, resource groups
- **Monitoring Layer** (02-monitoring): Log Analytics workspace

## Remote State References

This project reads from:
- Foundation layer: VNet, subnets, project metadata
- Monitoring layer: Log Analytics workspace

## Outputs

This project exports platform service IDs that can be consumed by:
- Application layer (04-application)

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan -var="tfstate_storage_account_name=<foundation-output>"

# Apply the configuration
terraform apply

# Get AKS credentials
az aks get-credentials --resource-group <rg-name> --name <aks-name>

# View outputs
terraform output
```

## Post-Deployment

After deploying the AKS cluster, you can connect to it:

```bash
# Get the connection command from outputs
terraform output get_credentials_command

# Verify connection
kubectl get nodes
```

## Configuration

Before deploying, copy `terraform.tfvars.example` to `terraform.tfvars` and update:
- `tfstate_storage_account_name`: Get this from foundation layer output
- Adjust AKS node sizes and counts based on your needs
