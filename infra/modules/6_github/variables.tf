variable "github_owner" { type = string }
variable "github_repo" { type = string }
variable "app_name" { type = string }
variable "resource_group_id" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }

variable "branch" {
  type    = string
  default = "main"
}

variable "role_name" {
  type    = string
  default = "Contributor"
}

variable "github_owner_id" {
  type        = string
  default     = null
  description = "Numeric GitHub owner ID, for immutable OIDC subject claims."
}

variable "github_repo_id" {
  type        = string
  default     = null
  description = "Numeric GitHub repository ID, for immutable OIDC subject claims."
}
