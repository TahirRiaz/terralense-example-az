variable "tfstate_storage_account_name" {
  description = "Name of the storage account containing Terraform state"
  type        = string
}

variable "acr_sku" {
  description = "SKU for Azure Container Registry"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.acr_sku)
    error_message = "ACR SKU must be Basic, Standard, or Premium."
  }
}

variable "acr_georeplication_enabled" {
  description = "Enable geo-replication for ACR (requires Premium SKU)"
  type        = bool
  default     = false
}

variable "acr_georeplication_location" {
  description = "Location for ACR geo-replication"
  type        = string
  default     = "westus"
}

variable "aks_sku_tier" {
  description = "SKU tier for AKS cluster"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.aks_sku_tier)
    error_message = "AKS SKU tier must be Free, Standard, or Premium."
  }
}

variable "aks_node_size" {
  description = "VM size for AKS nodes"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "aks_node_count" {
  description = "Initial number of nodes in the AKS cluster"
  type        = number
  default     = 2

  validation {
    condition     = var.aks_node_count >= 1 && var.aks_node_count <= 100
    error_message = "AKS node count must be between 1 and 100."
  }
}

variable "aks_min_node_count" {
  description = "Minimum number of nodes for AKS autoscaling"
  type        = number
  default     = 2
}

variable "aks_max_node_count" {
  description = "Maximum number of nodes for AKS autoscaling"
  type        = number
  default     = 5
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
