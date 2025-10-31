# Terralense Azure Demo

Production-grade Terraform repository for Azure with multi-project architecture and remote state references. Designed to showcase [Terralense](https://github.com/TahirRiaz/terralense) analysis capabilities.

## Overview

Four infrastructure layers with remote state dependencies:

1. **Foundation** - Network, resource groups, state storage
2. **Monitoring** - Logging and observability
3. **Platform** - AKS, container registry, Key Vault
4. **Application** - App Service, PostgreSQL, storage

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Azure Subscription                       │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │  01-foundation                                      │    │
│  │  • Virtual Network (10.0.0.0/16)                   │    │
│  │  • Subnets (AKS, App, DB, Management)              │    │
│  │  • Network Security Groups                          │    │
│  │  • Terraform State Storage                          │    │
│  └────────────────────────────────────────────────────┘    │
│                           │                                 │
│           ┌───────────────┴───────────────┐                │
│           │                               │                │
│  ┌────────▼────────────┐      ┌──────────▼──────────┐     │
│  │  02-monitoring       │      │  03-platform         │     │
│  │  • Log Analytics     │◄─────┤  • AKS Cluster       │     │
│  │  • App Insights      │      │  • Container Registry│     │
│  │  • Action Groups     │      │  • Key Vault         │     │
│  │  • Dashboards        │      │  • IAM Roles         │     │
│  └──────────────────────┘      └──────────────────────┘     │
│           │                               │                │
│           └───────────────┬───────────────┘                │
│                           │                                 │
│                  ┌────────▼────────────┐                    │
│                  │  04-application      │                    │
│                  │  • App Service       │                    │
│                  │  • PostgreSQL DB     │                    │
│                  │  • Storage Account   │                    │
│                  │  • Managed Identities│                    │
│                  └──────────────────────┘                    │
└─────────────────────────────────────────────────────────────┘
```

## Features

- Multi-project architecture with remote state sharing
- Public Azure modules from Terraform Registry
- Managed identities and Key Vault for secrets
- Zone-redundant high availability
- Centralized logging and monitoring
- Network segmentation with NSGs
- Reusable modules for tagging and naming

## Structure

```
├── projects/
│   ├── 01-foundation/     # Network, RGs, state storage
│   ├── 02-monitoring/     # Log Analytics, App Insights
│   ├── 03-platform/       # AKS, ACR, Key Vault
│   └── 04-application/    # App Service, PostgreSQL, Storage
├── modules/
│   ├── azure-tags/        # Standardized tagging
│   └── naming-convention/ # Resource naming
├── scripts/               # Helper scripts
└── .github/workflows/     # CI/CD pipelines
```

## Quick Start

**Prerequisites**: Azure CLI, Terraform 1.5+

```bash
# Login
az login

# Deploy all (automated)
./scripts/deploy-all.sh

# Or deploy individually
cd projects/01-foundation
terraform init && terraform apply
export TF_STATE=$(terraform output -raw tfstate_storage_account_name)

# Repeat for 02-monitoring, 03-platform, 04-application
# (Update tfstate_storage_account_name in each terraform.tfvars)
```

## Remote State

Projects reference each other using Azure Storage backend:

```hcl
data "terraform_remote_state" "foundation" {
  backend = "azurerm"
  config = {
    storage_account_name = var.tfstate_storage_account_name
    container_name       = "tfstate"
    key                  = "foundation.tfstate"
  }
}

locals {
  vnet_id = data.terraform_remote_state.foundation.outputs.vnet_id
}
```

## Cost

**~$255/month** (East US): AKS $140 | App Service $55 | PostgreSQL $25 | Other $35

## Scripts

```bash
./scripts/validate-all.sh   # Validate Terraform
./scripts/deploy-all.sh     # Deploy all layers
./scripts/destroy-all.sh    # Cleanup
```

## Terralense

```bash
terralense analyze --path .
terralense graph --output architecture.png
```

## License

MIT - see [LICENSE](LICENSE)
