module "base" {
  source = "../modules/1_base"

  location    = var.location
  name        = var.project
  alert_email = var.alert_email
}

module "storage" {
  source = "../modules/2_storage"

  name                = var.project
  suffix              = var.storage_prefix
  location            = var.location
  resource_group_name = module.base.resource_group_name

  depends_on = [module.base]
}

module "security" {
  source = "../modules/3_security"

  name                = var.project
  suffix              = var.security_prefix
  location            = var.location
  resource_group_name = module.base.resource_group_name
  tenant_id           = module.base.tenant_id
  client_id           = module.base.client_id
  object_id           = module.base.object_id

  depends_on = [module.storage]
}

module "monitoring" {
  source = "../modules/4_monitoring"

  name                = var.project
  location            = var.location
  resource_group_name = module.base.resource_group_name

  depends_on = [module.security]
}

module "ml_workspace" {
  source = "../modules/5_ml-workspace"

  name                    = var.project
  location                = var.location
  resource_group_name     = module.base.resource_group_name
  application_insights_id = module.monitoring.application_insights_id
  key_vault_id            = module.security.id
  storage_account_id      = module.storage.id

  depends_on = [module.monitoring]
}

data "azurerm_client_config" "current" {}

module "github" {
  source = "../modules/6_github"

  github_owner        = var.github_owner
  github_repo         = var.github_repo
  github_owner_id     = var.github_owner_id
  github_repo_id      = var.github_repo_id
  app_name            = "gh-mlops-${var.github_owner}"
  resource_group_id   = module.base.resource_group_id
  resource_group_name = module.base.resource_group_name
  location            = var.location
  depends_on          = [module.ml_workspace]
}