# Module for standardized Azure tags
# This ensures consistent tagging across all resources

locals {
  standard_tags = {
    Project       = var.project_name
    Environment   = var.environment
    ManagedBy     = "Terraform"
    Repository    = var.repository
    Layer         = var.layer
    CostCenter    = var.cost_center
    Owner         = var.owner
    LastUpdated   = timestamp()
  }

  # Merge standard tags with custom tags, custom tags take precedence
  merged_tags = merge(local.standard_tags, var.custom_tags)
}
