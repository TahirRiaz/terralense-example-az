terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "tfstate${var.environment}"
    container_name       = "tfstate"
    key                  = "foundation.tfstate"
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
}

# Random suffix for globally unique names
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Core Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}-${var.environment}-${var.location}"
  location = var.location
  tags     = local.common_tags
}

# Network Resource Group
resource "azurerm_resource_group" "network" {
  name     = "rg-${var.project_name}-network-${var.environment}-${var.location}"
  location = var.location
  tags     = local.common_tags
}

# Virtual Network
module "vnet" {
  source  = "Azure/vnet/azurerm"
  version = "~> 4.1"

  resource_group_name = azurerm_resource_group.network.name
  vnet_location       = azurerm_resource_group.network.location
  use_for_each        = true
  vnet_name           = "vnet-${var.project_name}-${var.environment}"
  address_space       = [var.vnet_address_space]

  subnet_prefixes = [
    var.subnet_aks,
    var.subnet_app_services,
    var.subnet_database,
    var.subnet_management
  ]

  subnet_names = [
    "snet-aks",
    "snet-app-services",
    "snet-database",
    "snet-management"
  ]

  subnet_service_endpoints = {
    "snet-database"     = ["Microsoft.Sql", "Microsoft.Storage"]
    "snet-app-services" = ["Microsoft.Web", "Microsoft.Storage"]
  }

  tags = local.common_tags
}

# Network Security Groups
resource "azurerm_network_security_group" "aks" {
  name                = "nsg-${var.project_name}-aks-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = local.common_tags
}

resource "azurerm_network_security_group" "app_services" {
  name                = "nsg-${var.project_name}-app-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = local.common_tags
}

resource "azurerm_network_security_group" "database" {
  name                = "nsg-${var.project_name}-db-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = local.common_tags

  security_rule {
    name                       = "AllowPostgreSQL"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = var.vnet_address_space
    destination_address_prefix = "*"
  }
}

# Storage Account for Terraform State (if not exists)
resource "azurerm_storage_account" "tfstate" {
  name                     = "tfstate${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  min_tls_version          = "TLS1_2"

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 30
    }

    container_delete_retention_policy {
      days = 30
    }
  }

  tags = local.common_tags
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.tfstate.name
  container_access_type = "private"
}
