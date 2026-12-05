output "workspace_name" {
  description = "Azure ML workspace name."
  value       = azurerm_machine_learning_workspace.this.name
}

output "workspace_id" {
  description = "Azure ML workspace ID."
  value       = azurerm_machine_learning_workspace.this.id
}

output "compute_name" {
  description = "CPU compute cluster name."
  value       = azurerm_machine_learning_compute_cluster.cpu.name
}
