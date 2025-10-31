locals {
  # Get values from foundation layer
  project_name  = data.terraform_remote_state.foundation.outputs.project_name
  environment   = data.terraform_remote_state.foundation.outputs.environment
  location      = data.terraform_remote_state.foundation.outputs.location
  subnet_ids    = data.terraform_remote_state.foundation.outputs.subnet_ids
  random_suffix = data.terraform_remote_state.foundation.outputs.random_suffix

  # Get values from monitoring layer
  log_analytics_workspace_id                  = data.terraform_remote_state.monitoring.outputs.log_analytics_workspace_id
  application_insights_instrumentation_key    = data.terraform_remote_state.monitoring.outputs.application_insights_instrumentation_key
  application_insights_connection_string      = data.terraform_remote_state.monitoring.outputs.application_insights_connection_string

  # Get values from platform layer
  key_vault_id = data.terraform_remote_state.platform.outputs.key_vault_id

  common_tags = merge(
    {
      Project     = local.project_name
      Environment = local.environment
      ManagedBy   = "Terraform"
      Repository  = "terralense-example-az"
      Layer       = "application"
    },
    var.tags
  )
}
