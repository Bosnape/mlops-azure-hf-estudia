# Storage account: 3 to 24 characters, lowercase letters and numbers only.
# With name "mlops-workshop" and an 8-character suffix, the name
# is 21 characters, within the limit.

resource "azurerm_storage_account" "this" {
  name                            = "st${replace(var.name, "-", "")}${var.suffix}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = var.tags
}