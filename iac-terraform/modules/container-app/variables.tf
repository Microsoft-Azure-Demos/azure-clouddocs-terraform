variable "name" {
  description = "Name of the CloudDocs Container App."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Container App."
  type        = string
}

variable "container_app_environment_id" {
  description = "Resource ID of the Container Apps Environment."
  type        = string
}

variable "container_image" {
  description = "Current fully-qualified container image; image updates are owned by GitHub Actions."
  type        = string
}

variable "registry_server" {
  description = "Login server for the existing Azure Container Registry."
  type        = string
}

variable "managed_identity_id" {
  description = "Resource ID of the user-assigned managed identity."
  type        = string
}

variable "managed_identity_client_id" {
  description = "Client ID of the user-assigned managed identity."
  type        = string
}

variable "storage_account_name" {
  description = "Storage account used by the document portal."
  type        = string
}

variable "storage_container_name" {
  description = "Private document container used by the portal."
  type        = string
}

variable "application_version" {
  description = "APP_VERSION value passed to the container."
  type        = string
}