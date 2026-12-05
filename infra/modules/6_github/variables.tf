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
