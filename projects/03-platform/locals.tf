locals {
  # Get values from foundation layer
  project_name  = data.terraform_remote_state.foundation.outputs.project_name
  environment   = data.terraform_remote_state.foundation.outputs.environment
  location      = data.terraform_remote_state.foundation.outputs.location
  subnet_ids    = data.terraform_remote_state.foundation.outputs.subnet_ids
  vnet_id       = data.terraform_remote_state.foundation.outputs.vnet_id
  random_suffix = data.terraform_remote_state.foundation.outputs.random_suffix

  # Get values from monitoring layer
  log_analytics_workspace_id   = data.terraform_remote_state.monitoring.outputs.log_analytics_workspace_id
  log_analytics_workspace_name = data.terraform_remote_state.monitoring.outputs.log_analytics_workspace_name

  common_tags = merge(
    {
      Project     = local.project_name
      Environment = local.environment
      ManagedBy   = "Terraform"
      Repository  = "terralense-example-az"
      Layer       = "platform"
    },
    var.tags
  )
}
