# GitHub Actions identity for OIDC.
#
# The original version created an Entra ID application. Educational tenants
# often block app registration for students (403 Authorization_RequestDenied),
# so this module uses a user-assigned managed identity instead. It lives in the
# resource group, needs only Azure RBAC permissions, and azure/login accepts
# its client ID exactly like an application's.

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Repositories that use GitHub's immutable subject claims send
# "repo:owner@owner_id/repo@repo_id:ref:..." instead of "repo:owner/repo:ref:...".
# Set both IDs to match that format; leave them null for the classic one.
locals {
  repo_part = (var.github_owner_id != null && var.github_repo_id != null
    ? "${var.github_owner}@${var.github_owner_id}/${var.github_repo}@${var.github_repo_id}"
  : "${var.github_owner}/${var.github_repo}")
  subject = "repo:${local.repo_part}:ref:refs/heads/${var.branch}"
}

resource "azurerm_user_assigned_identity" "github" {
  name                = "id-${var.app_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_federated_identity_credential" "branch" {
  name                      = "github-${var.branch}"
  user_assigned_identity_id = azurerm_user_assigned_identity.github.id
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = local.subject
  audience                  = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "github" {
  scope                = var.resource_group_id
  role_definition_name = var.role_name
  principal_id         = azurerm_user_assigned_identity.github.principal_id
  principal_type       = "ServicePrincipal"
}
