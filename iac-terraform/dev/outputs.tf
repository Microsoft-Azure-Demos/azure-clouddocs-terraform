output "resource_group_name" {
  description = "CloudDocs resource group."
  value       = module.resource_group.resource_group_name
}

output "storage_account_name" {
  description = "CloudDocs document storage account."
  value       = module.storage_account.storage_account_name
}

output "managed_identity_client_id" {
  description = "Client ID to use for local application configuration."
  value       = module.managed_identity.client_id
}

output "container_app_url" {
  description = "Public HTTPS URL for the CloudDocs Container App."
  value       = "https://${module.container_app.fqdn}"
}

output "container_app_id" {
  description = "Resource ID of the CloudDocs Container App."
  value       = module.container_app.id
}

output "github_actions_client_id" {
  description = "Application (client) ID to configure as AZURE_CLIENT_ID in GitHub Actions."
  value       = azuread_application.github.client_id
}

output "github_actions_tenant_id" {
  description = "Microsoft Entra tenant ID to configure as AZURE_TENANT_ID in GitHub Actions."
  value       = data.azurerm_client_config.current.tenant_id
}

output "azure_subscription_id" {
  description = "Azure subscription ID to configure as AZURE_SUBSCRIPTION_ID in GitHub Actions."
  value       = data.azurerm_client_config.current.subscription_id
}

output "acr_login_server" {
  description = "Login server for the CloudDocs Azure Container Registry."
  value       = module.container_registry.login_server
}