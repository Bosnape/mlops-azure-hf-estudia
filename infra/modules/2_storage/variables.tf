variable "name" {
  type        = string
  description = "Base name. Hyphens are removed to build the storage account name."
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "suffix" {
  type        = string
  description = "Short lowercase suffix that makes the global name unique."
}

variable "tags" {
  type    = map(string)
  default = {}
}