variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus"
}

variable "project" {
  description = "Short project name, used as the base name for resources."
  type        = string
}

variable "alert_email" {
  type        = string
  description = "Email address that receives budget alerts."
}

variable "storage_prefix" {
  type        = string
  description = "Prefix for the storage account name."
}

variable "security_prefix" {
  type        = string
  description = "Prefix for the security account name."
}

variable "github_owner" {
  type        = string
  description = "GitHub owner."
}

variable "github_repo" {
  type        = string
  description = "GitHub repository."
}
variable "github_owner_id" {
  type        = string
  default     = null
  description = "Numeric GitHub owner ID. Set it when GitHub sends immutable OIDC subject claims."
}

variable "github_repo_id" {
  type        = string
  default     = null
  description = "Numeric GitHub repository ID. Set it when GitHub sends immutable OIDC subject claims."
}
