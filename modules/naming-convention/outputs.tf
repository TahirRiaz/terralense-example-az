output "names" {
  description = "Map of standardized resource names"
  value       = local.names
}

output "base_name" {
  description = "Base name for resources"
  value       = local.base_name
}

output "resource_group" {
  description = "Resource group name"
  value       = local.names.resource_group
}

output "storage_account" {
  description = "Storage account name"
  value       = local.names.storage_account
}

output "key_vault" {
  description = "Key Vault name"
  value       = local.names.key_vault
}

output "aks_cluster" {
  description = "AKS cluster name"
  value       = local.names.aks_cluster
}

output "app_service" {
  description = "App Service name"
  value       = local.names.app_service
}
