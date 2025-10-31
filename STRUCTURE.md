# Repository Structure

Complete overview of the Terralense Azure Demo repository structure.

```
terralense-example-az/
│
├── .github/                              # GitHub specific files
│   └── workflows/                        # GitHub Actions workflows
│       ├── terraform-validate.yml        # Terraform validation on PR/push
│       ├── terraform-plan.yml            # Generate Terraform plans
│       └── documentation.yml             # Documentation checks
│
├── projects/                             # Terraform projects (infrastructure layers)
│   │
│   ├── 01-foundation/                    # Foundation layer (networking, RGs)
│   │   ├── main.tf                       # Main resource definitions
│   │   ├── variables.tf                  # Input variables
│   │   ├── outputs.tf                    # Output values (used by other projects)
│   │   ├── locals.tf                     # Local values and common tags
│   │   ├── terraform.tfvars.example      # Example configuration
│   │   └── README.md                     # Project documentation
│   │
│   ├── 02-monitoring/                    # Monitoring layer (Log Analytics, App Insights)
│   │   ├── main.tf                       # Monitoring resources
│   │   │   # - Reads foundation state (remote state)
│   │   ├── variables.tf                  # Input variables
│   │   ├── outputs.tf                    # Monitoring outputs (workspace IDs, keys)
│   │   ├── locals.tf                     # Local values from remote state
│   │   ├── terraform.tfvars.example      # Example configuration
│   │   └── README.md                     # Project documentation
│   │
│   ├── 03-platform/                      # Platform layer (AKS, ACR, Key Vault)
│   │   ├── main.tf                       # Platform resources
│   │   │   # - Reads foundation state (network, subnets)
│   │   │   # - Reads monitoring state (workspace ID)
│   │   ├── variables.tf                  # Input variables
│   │   ├── outputs.tf                    # Platform outputs (AKS, ACR, KV IDs)
│   │   ├── locals.tf                     # Local values from remote states
│   │   ├── terraform.tfvars.example      # Example configuration
│   │   └── README.md                     # Project documentation
│   │
│   └── 04-application/                   # Application layer (App Service, DB, Storage)
│       ├── main.tf                       # Application resources
│       │   # - Reads foundation state (metadata)
│       │   # - Reads monitoring state (App Insights)
│       │   # - Reads platform state (Key Vault)
│       ├── variables.tf                  # Input variables
│       ├── outputs.tf                    # Application outputs (URLs, connection info)
│       ├── locals.tf                     # Local values from remote states
│       ├── terraform.tfvars.example      # Example configuration
│       └── README.md                     # Project documentation
│
├── modules/                              # Reusable Terraform modules
│   │
│   ├── azure-tags/                       # Standardized tagging module
│   │   ├── main.tf                       # Tag generation logic
│   │   ├── variables.tf                  # Input variables
│   │   ├── outputs.tf                    # Generated tags output
│   │   └── README.md                     # Module documentation and usage
│   │
│   └── naming-convention/                # Resource naming module
│       ├── main.tf                       # Name generation logic
│       ├── variables.tf                  # Input variables
│       ├── outputs.tf                    # Generated names output
│       └── README.md                     # Module documentation and usage
│
├── scripts/                              # Helper scripts
│   ├── validate-all.sh                   # Validate all Terraform code
│   ├── format-all.sh                     # Format all Terraform files
│   ├── deploy-all.sh                     # Deploy all projects in order
│   ├── destroy-all.sh                    # Destroy all projects in reverse order
│   └── security-scan.sh                  # Run security scans (tfsec)
│
├── .editorconfig                         # Editor configuration
├── .gitignore                            # Git ignore patterns
├── .markdownlint.json                    # Markdown linting rules
│
├── README.md                             # Main repository documentation
├── QUICKSTART.md                         # Quick start guide
├── DEPLOYMENT.md                         # Detailed deployment guide
├── STRUCTURE.md                          # This file - repository structure
├── CONTRIBUTING.md                       # Contribution guidelines
├── CODE_OF_CONDUCT.md                    # Code of conduct
└── LICENSE                               # MIT License

```

## File Purposes

### Root Level Files

| File | Purpose |
|------|---------|
| `README.md` | Main documentation with architecture overview, features, and usage |
| `QUICKSTART.md` | Fast-track guide for getting started in minutes |
| `DEPLOYMENT.md` | Comprehensive deployment instructions with troubleshooting |
| `STRUCTURE.md` | Repository structure and file organization (this file) |
| `CONTRIBUTING.md` | Guidelines for contributing to the project |
| `CODE_OF_CONDUCT.md` | Community code of conduct |
| `LICENSE` | MIT License |
| `.gitignore` | Files and directories to exclude from git |
| `.editorconfig` | Code editor settings for consistent formatting |
| `.markdownlint.json` | Markdown linting configuration |

### Project Files (Common Pattern)

Each project follows the same structure:

| File | Purpose |
|------|---------|
| `main.tf` | Primary resource definitions and remote state data sources |
| `variables.tf` | Input variable declarations with types, defaults, validation |
| `outputs.tf` | Output value declarations (used by other projects via remote state) |
| `locals.tf` | Local values, often derived from remote state data sources |
| `terraform.tfvars.example` | Example variable values (copy to `terraform.tfvars`) |
| `README.md` | Project-specific documentation, resources, dependencies |

### Module Files

Local modules follow the same pattern:

| File | Purpose |
|------|---------|
| `main.tf` | Module logic and resource definitions |
| `variables.tf` | Input variable declarations |
| `outputs.tf` | Output value declarations |
| `README.md` | Module documentation with usage examples |

## Dependency Flow

```
┌─────────────────┐
│  01-foundation  │  (No dependencies)
└────────┬────────┘
         │
         ├──────────────┬──────────────┐
         │              │              │
         ▼              ▼              ▼
┌──────────────┐  ┌──────────┐  ┌──────────┐
│02-monitoring │  │          │  │          │
└──────┬───────┘  │          │  │          │
       │          │          │  │          │
       └──────────┴──────────┘  │          │
                  │              │          │
                  ▼              ▼          │
            ┌─────────────┐  ┌──────────┐  │
            │03-platform  │  │          │  │
            └──────┬──────┘  │          │  │
                   │         │          │  │
                   └─────────┴──────────┘  │
                             │              │
                             ▼              ▼
                        ┌─────────────────────┐
                        │  04-application     │
                        └─────────────────────┘
```

### Remote State References

| Project | Reads From | Uses |
|---------|------------|------|
| `02-monitoring` | `01-foundation` | project_name, environment, location |
| `03-platform` | `01-foundation` | vnet_id, subnet_ids, project_name, random_suffix |
| `03-platform` | `02-monitoring` | log_analytics_workspace_id |
| `04-application` | `01-foundation` | project_name, environment, random_suffix |
| `04-application` | `02-monitoring` | app_insights_key, connection_string |
| `04-application` | `03-platform` | key_vault_id |

## Resources by Project

### 01-foundation
- ✅ Resource Groups (main, network)
- ✅ Virtual Network with 4 subnets
- ✅ Network Security Groups
- ✅ Storage Account for Terraform state

### 02-monitoring
- ✅ Resource Group (monitoring)
- ✅ Log Analytics Workspace
- ✅ Application Insights
- ✅ Action Groups for alerts
- ✅ Metric Alerts
- ✅ Azure Portal Dashboard

### 03-platform
- ✅ Resource Group (platform)
- ✅ AKS Cluster (2-5 nodes, auto-scaling)
- ✅ Azure Container Registry
- ✅ Key Vault
- ✅ Diagnostic Settings
- ✅ IAM Role Assignments

### 04-application
- ✅ Resource Group (application)
- ✅ PostgreSQL Flexible Server (zone-redundant)
- ✅ Storage Account with containers
- ✅ App Service Plan
- ✅ Linux Web App
- ✅ Managed Identity
- ✅ Diagnostic Settings

## Module Usage

### Public Modules (from Terraform Registry)

Used in projects:

| Module | Version | Used In | Purpose |
|--------|---------|---------|---------|
| `Azure/vnet/azurerm` | ~> 4.1 | 01-foundation | Virtual network and subnets |
| `Azure/container-registry/azurerm` | ~> 1.0 | 03-platform | Container registry |
| `Azure/aks/azurerm` | ~> 9.0 | 03-platform | AKS cluster |

### Local Modules

Available for use:

| Module | Purpose | Example Usage |
|--------|---------|---------------|
| `modules/azure-tags` | Standardized resource tagging | `module.tags.tags` |
| `modules/naming-convention` | Consistent resource naming | `module.naming.names.storage_account` |

## Scripts Overview

| Script | Purpose | When to Use |
|--------|---------|-------------|
| `validate-all.sh` | Validate all Terraform | Before committing changes |
| `format-all.sh` | Format all `.tf` files | Before committing changes |
| `deploy-all.sh` | Deploy entire infrastructure | Initial deployment |
| `destroy-all.sh` | Destroy entire infrastructure | Cleanup |
| `security-scan.sh` | Run tfsec security scan | Before deployment, in CI |

## GitHub Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `terraform-validate.yml` | Push, PR | Validate syntax and run security scans |
| `terraform-plan.yml` | PR | Generate and comment plans on PRs |
| `documentation.yml` | PR | Check documentation completeness |

## Navigation Tips

### To deploy infrastructure:
```bash
# Start here
README.md → QUICKSTART.md → DEPLOYMENT.md

# Or use scripts
scripts/deploy-all.sh
```

### To understand a specific layer:
```bash
projects/<layer>/README.md
```

### To use a module:
```bash
modules/<module-name>/README.md
```

### To contribute:
```bash
CONTRIBUTING.md → CODE_OF_CONDUCT.md
```

## State Management

Each project maintains its own state file in Azure Storage:

```
Azure Storage Account: tfstateXXXXXX
Container: tfstate
├── foundation.tfstate      # 01-foundation state
├── monitoring.tfstate      # 02-monitoring state
├── platform.tfstate        # 03-platform state
└── application.tfstate     # 04-application state
```

Projects read other projects' state files via remote state data sources.

## Tags Applied to Resources

All resources are tagged with:
- `Project`: Project name
- `Environment`: Environment (dev/staging/prod/demo)
- `ManagedBy`: "Terraform"
- `Repository`: "terralense-example-az"
- `Layer`: Infrastructure layer name
- Custom tags from `terraform.tfvars`

## Naming Conventions

Resources follow Azure naming best practices:

| Resource Type | Pattern | Example |
|--------------|---------|---------|
| Resource Group | `rg-<project>-<workload>-<env>-<location>` | `rg-terralense-app-demo-eastus` |
| Virtual Network | `vnet-<project>-<env>` | `vnet-terralense-demo` |
| Subnet | `snet-<workload>` | `snet-aks` |
| AKS Cluster | `aks-<project>-<env>` | `aks-terralense-demo` |
| Storage Account | `st<project><env><suffix>` | `stterralensedemoabc123` |
| Key Vault | `kv-<project>-<env>-<suffix>` | `kv-terralense-demo-abc123` |
| App Service | `app-<project>-<env>-<suffix>` | `app-terralense-demo-abc123` |

## Getting Started

1. **Read**: `README.md` for overview
2. **Quick Deploy**: `QUICKSTART.md`
3. **Detailed Deploy**: `DEPLOYMENT.md`
4. **Understand Structure**: This file
5. **Contribute**: `CONTRIBUTING.md`

## Questions?

Check the README files in each directory for specific documentation.
