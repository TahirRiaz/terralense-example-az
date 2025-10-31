variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
  default     = "terralense"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "demo"

  validation {
    condition     = contains(["dev", "staging", "prod", "demo"], var.environment)
    error_message = "Environment must be dev, staging, prod, or demo."
  }
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_aks" {
  description = "Address prefix for AKS subnet"
  type        = string
  default     = "10.0.0.0/20"
}

variable "subnet_app_services" {
  description = "Address prefix for App Services subnet"
  type        = string
  default     = "10.0.16.0/24"
}

variable "subnet_database" {
  description = "Address prefix for Database subnet"
  type        = string
  default     = "10.0.17.0/24"
}

variable "subnet_management" {
  description = "Address prefix for Management subnet"
  type        = string
  default     = "10.0.18.0/24"
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
