locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repository  = "terralense-example-az"
      Layer       = "foundation"
    },
    var.tags
  )
}
