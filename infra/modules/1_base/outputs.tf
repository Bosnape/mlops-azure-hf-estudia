output "resource_group_name" {
  description = "Name of the resource group, used by the other modules."
  value       = azurerm_resource_group.this.name
}

output "resource_group_id" {
  description = "ID of the resource group."
  value       = azurerm_resource_group.this.id
}

output "location" {
  description = "Azure region of the resource group."
  value       = azurerm_resource_group.this.location
}

output "tenant_id" {
  description = "Azure AD tenant of the account running Terraform."
  value       = data.azurerm_client_config.current.tenant_id
}

output "client_id" {
  description = "Application (client) ID of the account running Terraform."
  value       = data.azurerm_client_config.current.client_id
}

output "object_id" {
  description = "Object ID of the account running Terraform, used for RBAC."
  value       = data.azurerm_client_config.current.object_id
}