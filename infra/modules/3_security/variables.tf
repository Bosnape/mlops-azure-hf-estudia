variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "suffix" {
  type        = string
  description = "Short suffix that makes the Key Vault name globally unique."
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "tenant_id" {
  type        = string
  description = "Azure AD tenant ID for the Key Vault."
}

variable "client_id" {
  type        = string
  description = "Application (client) ID of the deployer identity."
}

variable "object_id" {
  type        = string
  description = "Object ID of the deployer identity, used for Key Vault RBAC."
}