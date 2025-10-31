# Module for generating Azure resource names following naming conventions
# Based on Azure naming conventions and best practices

locals {
  # Base name components
  base_name = lower("${var.prefix}-${var.project_name}-${var.environment}")

  # Resource-specific names following Azure naming conventions
  names = {
    # Resource groups
    resource_group         = "rg-${var.project_name}-${var.workload}-${var.environment}-${var.location}"

    # Networking
    virtual_network        = "vnet-${var.project_name}-${var.environment}"
    subnet                 = "snet-${var.workload}"
    network_security_group = "nsg-${var.project_name}-${var.workload}-${var.environment}"
    public_ip              = "pip-${var.project_name}-${var.workload}-${var.environment}"

    # Compute
    virtual_machine        = "vm-${var.project_name}-${var.workload}-${var.environment}"
    aks_cluster            = "aks-${var.project_name}-${var.environment}"

    # Storage
    storage_account        = lower(replace("st${var.project_name}${var.environment}${var.suffix}", "-", ""))

    # Database
    sql_server             = "sql-${var.project_name}-${var.environment}-${var.suffix}"
    postgresql_server      = "psql-${var.project_name}-${var.environment}-${var.suffix}"

    # Platform
    container_registry     = lower(replace("acr${var.project_name}${var.environment}${var.suffix}", "-", ""))
    key_vault              = "kv-${var.project_name}-${var.environment}-${var.suffix}"

    # Application
    app_service_plan       = "asp-${var.project_name}-${var.environment}"
    app_service            = "app-${var.project_name}-${var.environment}-${var.suffix}"
    function_app           = "func-${var.project_name}-${var.environment}-${var.suffix}"

    # Monitoring
    log_analytics          = "log-${var.project_name}-${var.environment}"
    application_insights   = "appi-${var.project_name}-${var.environment}"
    action_group           = "ag-${var.project_name}-${var.environment}"
  }
}
