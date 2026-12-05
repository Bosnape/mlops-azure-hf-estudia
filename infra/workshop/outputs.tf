output "resource_group_name" {
  description = "Resource group name."
  value       = module.base.resource_group_name
}

output "azure_client_id" {
  description = "Client ID used by GitHub Actions OIDC."
  value       = module.github.client_id
}

output "azure_tenant_id" {
  description = "Azure tenant ID."
  value       = data.azurerm_client_config.current.tenant_id
}

output "azure_subscription_id" {
  description = "Azure subscription ID."
  value       = data.azurerm_client_config.current.subscription_id
}

output "github_repository" {
  description = "GitHub repository in owner/name format."
  value       = "${var.github_owner}/${var.github_repo}"
}

output "workspace_name" {
  description = "Azure ML workspace name."
  value       = module.ml_workspace.workspace_name
}

output "workspace_id" {
  description = "Azure ML workspace ID."
  value       = module.ml_workspace.workspace_id
}

output "compute_name" {
  description = "CPU compute cluster name."
  value       = module.ml_workspace.compute_name
}