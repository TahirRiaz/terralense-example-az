output "resource_group_name" {
  description = "Name of the application resource group"
  value       = azurerm_resource_group.application.name
}

output "resource_group_id" {
  description = "ID of the application resource group"
  value       = azurerm_resource_group.application.id
}

output "app_service_name" {
  description = "Name of the App Service"
  value       = azurerm_linux_web_app.main.name
}

output "app_service_id" {
  description = "ID of the App Service"
  value       = azurerm_linux_web_app.main.id
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = azurerm_linux_web_app.main.default_hostname
}

output "app_service_url" {
  description = "URL of the App Service"
  value       = "https://${azurerm_linux_web_app.main.default_hostname}"
}

output "app_service_identity_principal_id" {
  description = "Principal ID of the App Service managed identity"
  value       = azurerm_linux_web_app.main.identity[0].principal_id
}

output "postgres_server_name" {
  description = "Name of the PostgreSQL server"
  value       = azurerm_postgresql_flexible_server.main.name
}

output "postgres_server_fqdn" {
  description = "FQDN of the PostgreSQL server"
  value       = azurerm_postgresql_flexible_server.main.fqdn
}

output "postgres_database_name" {
  description = "Name of the PostgreSQL database"
  value       = azurerm_postgresql_flexible_server_database.app.name
}

output "postgres_admin_username" {
  description = "Administrator username for PostgreSQL"
  value       = var.postgres_admin_username
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.app.name
}

output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.app.id
}

output "storage_account_primary_blob_endpoint" {
  description = "Primary blob endpoint of the storage account"
  value       = azurerm_storage_account.app.primary_blob_endpoint
}

output "storage_containers" {
  description = "Map of storage container names"
  value = {
    uploads = azurerm_storage_container.uploads.name
    backups = azurerm_storage_container.backups.name
  }
}

output "connection_info" {
  description = "Application connection information"
  value = {
    app_url      = "https://${azurerm_linux_web_app.main.default_hostname}"
    db_host      = azurerm_postgresql_flexible_server.main.fqdn
    db_name      = azurerm_postgresql_flexible_server_database.app.name
    db_user      = var.postgres_admin_username
    storage_name = azurerm_storage_account.app.name
  }
}
