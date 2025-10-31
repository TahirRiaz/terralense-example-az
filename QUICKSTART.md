# Quick Start

Get the Terralense Azure Demo running in ~25 minutes.

## Prerequisites

- Azure CLI + Terraform 1.5+
- Azure subscription with Contributor access

## Deploy

```bash
# 1. Login
az login

# 2. Clone
git clone https://github.com/your-org/terralense-example-az.git
cd terralense-example-az

# 3. Deploy (automated)
./scripts/deploy-all.sh
```

## What Gets Deployed

| Layer | Resources | Time |
|-------|-----------|------|
| Foundation | VNet, Subnets, NSGs, Storage | ~3 min |
| Monitoring | Log Analytics, App Insights | ~2 min |
| Platform | AKS (2 nodes), ACR, Key Vault | ~15 min |
| Application | App Service, PostgreSQL, Storage | ~5 min |
| **Total** | ~25 resources | **~25 min** |

**Cost**: ~$255/month (East US)

## Verify

```bash
# Check AKS
cd projects/03-platform
az aks get-credentials --resource-group $(terraform output -raw resource_group_name) --name $(terraform output -raw aks_cluster_name)
kubectl get nodes

# Check App
cd ../04-application
curl $(terraform output -raw app_service_url)/health
```

## Manual Deployment

```bash
# 1. Foundation
cd projects/01-foundation
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform apply
export TF_STATE=$(terraform output -raw tfstate_storage_account_name)

# 2. Monitoring
cd ../02-monitoring
cp terraform.tfvars.example terraform.tfvars
# Edit: set tfstate_storage_account_name=$TF_STATE
terraform init && terraform apply

# 3. Platform
cd ../03-platform
cp terraform.tfvars.example terraform.tfvars
# Edit: set tfstate_storage_account_name=$TF_STATE
terraform init && terraform apply

# 4. Application
cd ../04-application
cp terraform.tfvars.example terraform.tfvars
# Edit: set tfstate_storage_account_name=$TF_STATE
terraform init && terraform apply
```

## Cleanup

```bash
./scripts/destroy-all.sh
```

## Next Steps

- **Explore**: See [ARCHITECTURE.md](ARCHITECTURE.md) for details
- **Customize**: Edit `terraform.tfvars` files
- **Analyze**: Run `terralense analyze --path .`
