output "resource_group_name" {
  description = "Name of the main resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID of the main resource group"
  value       = azurerm_resource_group.main.id
}

output "network_resource_group_name" {
  description = "Name of the network resource group"
  value       = azurerm_resource_group.network.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.vnet.vnet_id
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = module.vnet.vnet_name
}

output "vnet_address_space" {
  description = "Address space of the virtual network"
  value       = module.vnet.vnet_address_space
}

output "subnet_ids" {
  description = "Map of subnet names to IDs"
  value = {
    aks          = module.vnet.vnet_subnets_name_id["snet-aks"]
    app_services = module.vnet.vnet_subnets_name_id["snet-app-services"]
    database     = module.vnet.vnet_subnets_name_id["snet-database"]
    management   = module.vnet.vnet_subnets_name_id["snet-management"]
  }
}

output "nsg_ids" {
  description = "Map of NSG names to IDs"
  value = {
    aks          = azurerm_network_security_group.aks.id
    app_services = azurerm_network_security_group.app_services.id
    database     = azurerm_network_security_group.database.id
  }
}

output "location" {
  description = "Azure region where resources are deployed"
  value       = var.location
}

output "environment" {
  description = "Environment name"
  value       = var.environment
}

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

output "tfstate_storage_account_name" {
  description = "Name of the storage account used for Terraform state"
  value       = azurerm_storage_account.tfstate.name
}

output "tfstate_container_name" {
  description = "Name of the container used for Terraform state"
  value       = azurerm_storage_container.tfstate.name
}

output "random_suffix" {
  description = "Random suffix for globally unique names"
  value       = random_string.suffix.result
}
