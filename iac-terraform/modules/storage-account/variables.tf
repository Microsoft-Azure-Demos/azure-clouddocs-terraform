variable "resource_group_name" {
  description = "Resource group containing the storage account."
  type        = string
}

variable "selected_region" {
  description = "Azure region for the storage account."
  type        = string
}

variable "storage_account_name" {
  description = "Name of the StorageV2 account."
  type        = string
}

variable "storage_container_name" {
  description = "Name of the private documents container."
  type        = string
}

variable "account_replication_type" {
  description = "Storage account replication type."
  type        = string
  default     = "RAGRS"
}