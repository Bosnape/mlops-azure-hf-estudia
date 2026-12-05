# Azure ML workspace and CPU compute.

resource "azurerm_machine_learning_workspace" "this" {
  name                    = "mlw-${var.name}"
  location                = var.location
  resource_group_name     = var.resource_group_name
  application_insights_id = var.application_insights_id
  key_vault_id            = var.key_vault_id
  storage_account_id      = var.storage_account_id

  identity {
    type = "SystemAssigned"
  }
}


resource "azurerm_machine_learning_compute_cluster" "cpu" {
  name                          = "cpu-taller"
  location                      = var.location
  vm_size                       = var.compute_vm_size
  vm_priority                   = "Dedicated"
  machine_learning_workspace_id = azurerm_machine_learning_workspace.this.id

  scale_settings {
    min_node_count                       = 0
    max_node_count                       = 1
    scale_down_nodes_after_idle_duration = "PT5M"
  }

  identity {
    type = "SystemAssigned"
  }
}