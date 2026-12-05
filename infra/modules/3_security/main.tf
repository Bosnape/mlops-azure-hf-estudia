# Key Vault: 3 to 24 characters. "kv-mlops-workshop-" is 16 characters,
# so the suffix can be up to 8 characters.

resource "azurerm_key_vault" "this" {
  name                       = "kv-${var.name}-${var.suffix}"
  resource_group_name        = var.resource_group_name
  location                   = var.location
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  tags                       = var.tags
}

# Lets the account running Terraform write secrets into the vault.
resource "azurerm_role_assignment" "deployer_secrets" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = var.object_id
}