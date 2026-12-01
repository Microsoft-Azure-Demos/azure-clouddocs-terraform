
data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "acr" {
  name = var.acr_resource_group_name
}

module "resource_group" {
  source = "../modules/resource-group"

  resource_group_name = var.resource_group_name
  selected_region     = var.location
}

module "storage_account" {
  source = "../modules/storage-account"

  resource_group_name      = module.resource_group.resource_group_name
  selected_region          = module.resource_group.location
  storage_account_name     = var.storage_account_name
  storage_container_name   = var.storage_container_name
  account_replication_type = var.storage_replication_type
}

module "managed_identity" {
  source = "../modules/managed-identity"

  name                = var.managed_identity_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.location
}

module "container_registry" {
  source = "../modules/container-registry"

  name                = var.acr_name
  resource_group_name = data.azurerm_resource_group.acr.name
  location            = data.azurerm_resource_group.acr.location
  sku                 = var.acr_sku
}

module "container_app_environment" {
  source = "../modules/container-app-environment"

  name                         = var.container_app_environment_name
  resource_group_name          = module.resource_group.resource_group_name
  location                     = module.resource_group.location
  log_analytics_workspace_name = var.log_analytics_workspace_name
  log_retention_days           = var.log_retention_days
}

module "role_assignments" {
  source = "../modules/role-assignments"

  principal_id       = module.managed_identity.principal_id
  acr_id             = module.container_registry.id
  storage_account_id = module.storage_account.storage_account_id
}

module "container_app" {
  source = "../modules/container-app"

  name                         = var.container_app_name
  resource_group_name          = module.resource_group.resource_group_name
  container_app_environment_id = module.container_app_environment.id
  container_image              = var.container_image
  registry_server              = module.container_registry.login_server
  managed_identity_id          = module.managed_identity.id
  managed_identity_client_id   = module.managed_identity.client_id
  storage_account_name         = module.storage_account.storage_account_name
  storage_container_name       = module.storage_account.storage_container_name
  application_version          = var.application_version

  depends_on = [module.role_assignments]
}

resource "azuread_application" "github" {
  display_name = var.github_actions_app_name
  owners       = [data.azurerm_client_config.current.object_id]
}

resource "azuread_service_principal" "github" {
  client_id = azuread_application.github.client_id
  owners    = [data.azurerm_client_config.current.object_id]
}

resource "azuread_application_federated_identity_credential" "github_main" {
  application_id = azuread_application.github.id
  display_name   = "github-main"
  description    = "GitHub Actions OIDC credential for pushes to the main branch"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repository_owner}@${var.github_repository_owner_id}/${var.github_repository_name}@${var.github_repository_id}:ref:refs/heads/${var.github_default_branch}"
}

resource "azurerm_role_assignment" "github_acr_push" {
  scope                = module.container_registry.id
  role_definition_name = "AcrPush"
  principal_id         = azuread_service_principal.github.object_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "github_container_app_contributor" {
  scope                = module.container_app.id
  role_definition_name = "Container Apps Contributor"
  principal_id         = azuread_service_principal.github.object_id
  principal_type       = "ServicePrincipal"
}
