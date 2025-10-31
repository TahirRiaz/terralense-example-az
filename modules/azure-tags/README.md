# Azure Tags Module

A reusable module for creating standardized Azure resource tags across the infrastructure.

## Purpose

This module ensures consistent tagging across all Azure resources by:
- Providing standard tags (Project, Environment, ManagedBy, etc.)
- Allowing custom tags to be merged
- Including a timestamp for tracking updates

## Usage

```hcl
module "tags" {
  source = "../../modules/azure-tags"

  project_name = "terralense"
  environment  = "demo"
  layer        = "application"
  cost_center  = "Engineering"
  owner        = "Platform Team"

  custom_tags = {
    CustomKey = "CustomValue"
  }
}

resource "azurerm_resource_group" "example" {
  name     = "rg-example"
  location = "eastus"
  tags     = module.tags.tags
}
```

## Standard Tags

The module automatically creates the following tags:
- `Project`: Project name
- `Environment`: Environment (dev, staging, prod)
- `ManagedBy`: Always set to "Terraform"
- `Repository`: Repository name
- `Layer`: Infrastructure layer
- `CostCenter`: Cost center for billing
- `Owner`: Resource owner
- `LastUpdated`: Timestamp of last update

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| project_name | Name of the project | string | Yes |
| environment | Environment name | string | Yes |
| layer | Infrastructure layer | string | Yes |
| repository | Repository name | string | No |
| cost_center | Cost center for billing | string | No |
| owner | Resource owner | string | No |
| custom_tags | Additional custom tags | map(string) | No |

## Outputs

| Name | Description |
|------|-------------|
| tags | Merged standard and custom tags |
| standard_tags | Standard tags only |
