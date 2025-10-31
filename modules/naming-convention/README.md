# Azure Naming Convention Module

A reusable module for generating consistent Azure resource names following Microsoft's naming conventions and best practices.

## Purpose

This module provides:
- Standardized naming patterns for all Azure resource types
- Compliance with Azure naming rules (length, characters, etc.)
- Consistent format across environments
- Support for globally unique names

## Naming Pattern

The module follows this general pattern:
```
<resource-type>-<project-name>-<workload>-<environment>-<location/suffix>
```

Examples:
- Resource Group: `rg-terralense-app-demo-eastus`
- Storage Account: `stterralensedemoabc123`
- AKS Cluster: `aks-terralense-demo`
- Key Vault: `kv-terralense-demo-abc123`

## Usage

```hcl
module "naming" {
  source = "../../modules/naming-convention"

  project_name = "terralense"
  environment  = "demo"
  location     = "eastus"
  workload     = "app"
  suffix       = "abc123"
}

resource "azurerm_resource_group" "example" {
  name     = module.naming.names.resource_group
  location = var.location
}

resource "azurerm_storage_account" "example" {
  name                = module.naming.names.storage_account
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
}
```

## Azure Naming Rules

The module ensures compliance with Azure naming rules:
- Storage accounts: lowercase, alphanumeric only, 3-24 characters
- Key Vaults: alphanumeric and hyphens, 3-24 characters
- Resource groups: alphanumeric, periods, underscores, hyphens, and parentheses

## Supported Resources

The module provides names for:
- Resource groups
- Networking (VNet, Subnet, NSG, Public IP)
- Compute (VM, AKS)
- Storage (Storage Account)
- Database (SQL Server, PostgreSQL)
- Platform (ACR, Key Vault)
- Application (App Service, Function App)
- Monitoring (Log Analytics, Application Insights, Action Groups)

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| project_name | Project name | string | Yes |
| environment | Environment name | string | Yes |
| location | Azure location | string | Yes |
| workload | Workload name | string | No |
| prefix | Prefix for names | string | No |
| suffix | Suffix for unique names | string | No |

## Outputs

| Name | Description |
|------|-------------|
| names | Map of all resource names |
| base_name | Base name for resources |
| resource_group | Resource group name |
| storage_account | Storage account name |
| key_vault | Key Vault name |
| aks_cluster | AKS cluster name |
| app_service | App Service name |
