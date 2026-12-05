variable "name" {
  description = "Base name for monitoring resources."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the monitoring workspace."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
