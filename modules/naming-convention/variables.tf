variable "prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "location" {
  description = "Azure location"
  type        = string
}

variable "workload" {
  description = "Workload name (e.g., app, data, network)"
  type        = string
  default     = "main"
}

variable "suffix" {
  description = "Suffix for globally unique names (e.g., random string)"
  type        = string
  default     = ""
}
