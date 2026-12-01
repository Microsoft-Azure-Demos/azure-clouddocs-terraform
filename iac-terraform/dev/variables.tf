variable "resource_group_name" {
  description = "Resource group that contains the CloudDocs resources."
  type        = string
  default     = "ci-clouddocs-rg"
}

variable "location" {
  description = "Azure region for the CloudDocs resources."
  type        = string
  default     = "Germany West Central"
}

variable "storage_account_name" {
  description = "Application storage account name."
  type        = string
  default     = "gamorcicd"
}

variable "storage_container_name" {
  description = "Private document container."
  type        = string
  default     = "documents"
}

variable "storage_replication_type" {
  description = "Storage account replication type."
  type        = string
  default     = "RAGRS"
}

variable "managed_identity_name" {
  description = "Name of the user-assigned identity attached to the Container App."
  type        = string
  default     = "clouddocs-acr-identity"
}

variable "acr_name" {
  description = "Globally unique Azure Container Registry name."
  type        = string
  default     = "awudi18acr"
}

variable "acr_resource_group_name" {
  description = "Existing resource group containing the Azure Container Registry."
  type        = string
  default     = "acr_rg"
}

variable "acr_sku" {
  description = "Azure Container Registry SKU."
  type        = string
  default     = "Basic"
}

variable "container_app_name" {
  description = "Name of the CloudDocs Container App."
  type        = string
  default     = "clouddocs-app"
}

variable "container_app_environment_name" {
  description = "Name of the Container Apps Environment."
  type        = string
  default     = "clouddocs-env"
}

variable "container_image" {
  description = "Initial Container App image; GitHub Actions owns later image updates."
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "application_version" {
  description = "Initial APP_VERSION environment variable value."
  type        = string
  default     = "1.0.0"
}

variable "github_actions_app_name" {
  description = "Microsoft Entra application name for GitHub Actions OIDC."
  type        = string
  default     = "github-clouddocs-cicd"
}

variable "github_repository_owner" {
  description = "GitHub organization or username for the OIDC subject."
  type        = string
  default     = "Microsoft-Azure-Demos"
}

variable "github_repository_owner_id" {
  description = "Immutable GitHub organization or user ID included in the OIDC subject."
  type        = string
}

variable "github_repository_name" {
  description = "GitHub repository name for the OIDC subject."
  type        = string
  default     = "azure-clouddocs-terraform"
}

variable "github_repository_id" {
  description = "Immutable GitHub repository ID included in the OIDC subject."
  type        = string
}

variable "github_default_branch" {
  description = "Branch authorized to use GitHub OIDC."
  type        = string
  default     = "main"
}

variable "log_analytics_workspace_name" {
  description = "Name of the Container Apps Log Analytics workspace."
  type        = string
  default     = "clouddocs-law"
}

variable "log_retention_days" {
  description = "Log Analytics retention period in days."
  type        = number
  default     = 30
}