output "tags" {
  description = "Merged tags to apply to resources"
  value       = local.merged_tags
}

output "standard_tags" {
  description = "Standard tags only"
  value       = local.standard_tags
}
