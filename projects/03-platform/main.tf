terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.45"
    }
  }

  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "tfstate${var.environment}"
    container_name       = "tfstate"
    key                  = "platform.tfstate"
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
}

provider "azuread" {}

# Remote state references
data "terraform_remote_state" "foundation" {
  backend = "azurerm"

  config = {
    resource_group_name  = "tfstate-rg"
    storage_account_name = var.tfstate_storage_account_name
    container_name       = "tfstate"
    key                  = "foundation.tfstate"
  }
}

data "terraform_remote_state" "monitoring" {
  backend = "azurerm"

  config = {
    resource_group_name  = "tfstate-rg"
    storage_account_name = var.tfstate_storage_account_name
    container_name       = "tfstate"
    key                  = "monitoring.tfstate"
  }
}

# Current Azure client configuration
data "azurerm_client_config" "current" {}

# Platform Resource Group
resource "azurerm_resource_group" "platform" {
  name     = "rg-${local.project_name}-platform-${local.environment}-${local.location}"
  location = local.location
  tags     = local.common_tags
}

# Azure Container Registry
resource "azurerm_container_registry" "acr" {
  name                = "acr${local.project_name}${local.environment}${local.random_suffix}"
  resource_group_name = azurerm_resource_group.platform.name
  location            = azurerm_resource_group.platform.location
  sku                 = var.acr_sku
  admin_enabled       = false

  dynamic "georeplications" {
    for_each = var.acr_georeplication_enabled ? [var.acr_georeplication_location] : []
    content {
      location = georeplications.value
      tags     = local.common_tags
    }
  }

  tags = local.common_tags
}

# Key Vault
resource "azurerm_key_vault" "main" {
  name                        = "kv-${local.project_name}-${local.environment}-${local.random_suffix}"
  location                    = azurerm_resource_group.platform.location
  resource_group_name         = azurerm_resource_group.platform.name
  enabled_for_disk_encryption = true
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false
  sku_name                    = "standard"

  network_acls {
    bypass         = "AzureServices"
    default_action = "Allow"
  }

  tags = local.common_tags
}

# Key Vault Access Policy for current user
resource "azurerm_key_vault_access_policy" "current_user" {
  key_vault_id = azurerm_key_vault.main.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  key_permissions = [
    "Get", "List", "Create", "Delete", "Update", "Recover", "Purge", "GetRotationPolicy"
  ]

  secret_permissions = [
    "Get", "List", "Set", "Delete", "Recover", "Purge"
  ]

  certificate_permissions = [
    "Get", "List", "Create", "Delete", "Update", "Recover", "Purge"
  ]
}

# AKS Cluster
module "aks" {
  source  = "Azure/aks/azurerm"
  version = "~> 9.0"

  resource_group_name               = azurerm_resource_group.platform.name
  location                          = azurerm_resource_group.platform.location
  cluster_name                      = "aks-${local.project_name}-${local.environment}"
  prefix                            = "aks${local.project_name}"
  network_plugin                    = "azure"
  vnet_subnet_id                    = local.subnet_ids.aks
  os_disk_size_gb                   = 50
  sku_tier                          = var.aks_sku_tier
  rbac_aad                          = true
  rbac_aad_managed                  = true
  role_based_access_control_enabled = true
  private_cluster_enabled           = false
  agents_size                       = var.aks_node_size
  agents_count                      = var.aks_node_count
  agents_min_count                  = var.aks_min_node_count
  agents_max_count                  = var.aks_max_node_count
  enable_auto_scaling               = true
  agents_pool_name                  = "system"
  agents_availability_zones         = ["1", "2", "3"]
  agents_type                       = "VirtualMachineScaleSets"

  agents_labels = {
    "nodepool" = "system"
  }

  agents_tags = local.common_tags

  network_policy             = "azure"
  net_profile_dns_service_ip = "10.0.64.10"
  net_profile_service_cidr   = "10.0.64.0/19"

  log_analytics_workspace = {
    id   = local.log_analytics_workspace_id
    name = local.log_analytics_workspace_name
  }

  key_vault_secrets_provider_enabled = true

  tags = local.common_tags

  depends_on = [
    azurerm_resource_group.platform
  ]
}

# Role assignment for AKS to pull from ACR
resource "azurerm_role_assignment" "aks_acr_pull" {
  principal_id                     = module.aks.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true
}

# Diagnostic settings for AKS
resource "azurerm_monitor_diagnostic_setting" "aks" {
  name                       = "diag-aks-${local.project_name}-${local.environment}"
  target_resource_id         = module.aks.aks_id
  log_analytics_workspace_id = local.log_analytics_workspace_id

  enabled_log {
    category = "kube-apiserver"
  }

  enabled_log {
    category = "kube-controller-manager"
  }

  enabled_log {
    category = "kube-scheduler"
  }

  enabled_log {
    category = "kube-audit"
  }

  enabled_log {
    category = "cluster-autoscaler"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# Diagnostic settings for ACR
resource "azurerm_monitor_diagnostic_setting" "acr" {
  name                       = "diag-acr-${local.project_name}-${local.environment}"
  target_resource_id         = azurerm_container_registry.acr.id
  log_analytics_workspace_id = local.log_analytics_workspace_id

  enabled_log {
    category = "ContainerRegistryRepositoryEvents"
  }

  enabled_log {
    category = "ContainerRegistryLoginEvents"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}
