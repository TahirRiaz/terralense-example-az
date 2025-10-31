variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "repository" {
  description = "Repository name or URL"
  type        = string
  default     = "terralense-example-az"
}

variable "layer" {
  description = "Infrastructure layer (foundation, platform, application, monitoring)"
  type        = string
}

variable "cost_center" {
  description = "Cost center for billing"
  type        = string
  default     = ""
}

variable "owner" {
  description = "Owner or team responsible for the resources"
  type        = string
  default     = ""
}

variable "custom_tags" {
  description = "Additional custom tags to merge with standard tags"
  type        = map(string)
  default     = {}
}
