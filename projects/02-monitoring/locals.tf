locals {
  # Get values from foundation layer
  project_name = data.terraform_remote_state.foundation.outputs.project_name
  environment  = data.terraform_remote_state.foundation.outputs.environment
  location     = data.terraform_remote_state.foundation.outputs.location

  common_tags = merge(
    {
      Project     = local.project_name
      Environment = local.environment
      ManagedBy   = "Terraform"
      Repository  = "terralense-example-az"
      Layer       = "monitoring"
    },
    var.tags
  )
}
