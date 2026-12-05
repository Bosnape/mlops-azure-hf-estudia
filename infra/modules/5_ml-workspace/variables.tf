variable "name" {
  description = "Base name for the Azure ML workspace."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the Azure ML workspace."
  type        = string
}

variable "application_insights_id" {
  description = "Application Insights resource ID used by the workspace."
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault resource ID used by the workspace."
  type        = string
}

variable "storage_account_id" {
  description = "Storage account resource ID used by the workspace."
  type        = string
}

variable "compute_vm_size" {
  description = "VM size for the CPU compute cluster."
  type        = string
  default     = "Standard_DS2_v2"
}
