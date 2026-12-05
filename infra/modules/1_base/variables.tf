variable "name" {
  type        = string
  description = "Base name for the workshop resources, for example mlops-taller."
  default     = "mlops-workshop"
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to every resource in the group."
  default     = { "Environment" = "workshop", "Project" = "MLOps" }
}

variable "monthly_budget" {
  type        = number
  description = "Monthly budget in USD for the resource group."
  default     = 20
}

variable "alert_email" {
  type        = string
  description = "Email address that receives budget alerts."
}

variable "budget_start_date" {
  type        = string
  description = "Budget period start, RFC3339, first day of the month (YYYY-MM-DDTHH:MM:SSZ)."
  default     = "2026-12-01T00:00:00Z"
}