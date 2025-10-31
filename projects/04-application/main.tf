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
    key                  = "application.tfstate"
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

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

data "terraform_remote_state" "platform" {
  backend = "azurerm"

  config = {
    resource_group_name  = "tfstate-rg"
    storage_account_name = var.tfstate_storage_account_name
    container_name       = "tfstate"
    key                  = "platform.tfstate"
  }
}

# Application Resource Group
resource "azurerm_resource_group" "application" {
  name     = "rg-${local.project_name}-app-${local.environment}-${local.location}"
  location = local.location
  tags     = local.common_tags
}

# Random password for database
resource "random_password" "db_password" {
  length  = 32
  special = true
}

# Store database password in Key Vault
resource "azurerm_key_vault_secret" "db_password" {
  name         = "postgres-admin-password"
  value        = random_password.db_password.result
  key_vault_id = local.key_vault_id
}

# PostgreSQL Flexible Server
resource "azurerm_postgresql_flexible_server" "main" {
  name                   = "psql-${local.project_name}-${local.environment}-${local.random_suffix}"
  resource_group_name    = azurerm_resource_group.application.name
  location               = azurerm_resource_group.application.location
  version                = var.postgres_version
  administrator_login    = var.postgres_admin_username
  administrator_password = random_password.db_password.result
  zone                   = "1"
  storage_mb             = var.postgres_storage_mb
  sku_name               = var.postgres_sku_name
  backup_retention_days  = 7

  high_availability {
    mode = "ZoneRedundant"
  }

  tags = local.common_tags
}

# PostgreSQL Database
resource "azurerm_postgresql_flexible_server_database" "app" {
  name      = var.database_name
  server_id = azurerm_postgresql_flexible_server.main.id
  collation = "en_US.utf8"
  charset   = "utf8"
}

# PostgreSQL Firewall Rule to allow Azure services
resource "azurerm_postgresql_flexible_server_firewall_rule" "azure_services" {
  name             = "AllowAzureServices"
  server_id        = azurerm_postgresql_flexible_server.main.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# Storage Account for application data
resource "azurerm_storage_account" "app" {
  name                     = "st${local.project_name}${local.environment}${local.random_suffix}"
  resource_group_name      = azurerm_resource_group.application.name
  location                 = azurerm_resource_group.application.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_replication_type
  min_tls_version          = "TLS1_2"

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  tags = local.common_tags
}

# Storage Containers
resource "azurerm_storage_container" "uploads" {
  name                  = "uploads"
  storage_account_name  = azurerm_storage_account.app.name
  container_access_type = "private"
}

resource "azurerm_storage_container" "backups" {
  name                  = "backups"
  storage_account_name  = azurerm_storage_account.app.name
  container_access_type = "private"
}

# App Service Plan
resource "azurerm_service_plan" "main" {
  name                = "asp-${local.project_name}-${local.environment}"
  resource_group_name = azurerm_resource_group.application.name
  location            = azurerm_resource_group.application.location
  os_type             = "Linux"
  sku_name            = var.app_service_sku

  tags = local.common_tags
}

# App Service (Web App)
resource "azurerm_linux_web_app" "main" {
  name                = "app-${local.project_name}-${local.environment}-${local.random_suffix}"
  resource_group_name = azurerm_resource_group.application.name
  location            = azurerm_service_plan.main.location
  service_plan_id     = azurerm_service_plan.main.id

  site_config {
    always_on = var.app_service_always_on

    application_stack {
      node_version = "18-lts"
    }

    health_check_path = "/health"
  }

  app_settings = {
    "APPINSIGHTS_INSTRUMENTATIONKEY"             = local.application_insights_instrumentation_key
    "APPLICATIONINSIGHTS_CONNECTION_STRING"      = local.application_insights_connection_string
    "ApplicationInsightsAgent_EXTENSION_VERSION" = "~3"
    "DATABASE_HOST"                              = azurerm_postgresql_flexible_server.main.fqdn
    "DATABASE_NAME"                              = azurerm_postgresql_flexible_server_database.app.name
    "DATABASE_USER"                              = var.postgres_admin_username
    "STORAGE_ACCOUNT_NAME"                       = azurerm_storage_account.app.name
    "STORAGE_CONTAINER_UPLOADS"                  = azurerm_storage_container.uploads.name
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Grant App Service access to Key Vault
resource "azurerm_key_vault_access_policy" "app_service" {
  key_vault_id = local.key_vault_id
  tenant_id    = azurerm_linux_web_app.main.identity[0].tenant_id
  object_id    = azurerm_linux_web_app.main.identity[0].principal_id

  secret_permissions = [
    "Get", "List"
  ]
}

# Grant App Service access to Storage Account
resource "azurerm_role_assignment" "app_storage" {
  scope                = azurerm_storage_account.app.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_web_app.main.identity[0].principal_id
}

# Diagnostic settings for App Service
resource "azurerm_monitor_diagnostic_setting" "app_service" {
  name                       = "diag-app-${local.project_name}-${local.environment}"
  target_resource_id         = azurerm_linux_web_app.main.id
  log_analytics_workspace_id = local.log_analytics_workspace_id

  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }

  enabled_log {
    category = "AppServiceAppLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# Diagnostic settings for PostgreSQL
resource "azurerm_monitor_diagnostic_setting" "postgres" {
  name                       = "diag-psql-${local.project_name}-${local.environment}"
  target_resource_id         = azurerm_postgresql_flexible_server.main.id
  log_analytics_workspace_id = local.log_analytics_workspace_id

  enabled_log {
    category = "PostgreSQLLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# Diagnostic settings for Storage Account
resource "azurerm_monitor_diagnostic_setting" "storage" {
  name                       = "diag-st-${local.project_name}-${local.environment}"
  target_resource_id         = azurerm_storage_account.app.id
  log_analytics_workspace_id = local.log_analytics_workspace_id

  metric {
    category = "Transaction"
    enabled  = true
  }
}
