variable "principal_id" {
  description = "Object ID of the Container App's user-assigned managed identity."
  type        = string
}

variable "acr_id" {
  description = "Resource ID of the existing Azure Container Registry."
  type        = string
}

variable "storage_account_id" {
  description = "Resource ID of the document storage account."
  type        = string
}