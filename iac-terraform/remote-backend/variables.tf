variable "selected_region" {
  description = "Azure region for the Terraform state resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the Terraform state resources."
  type        = string
}

variable "storage_account_name" {
  description = "Globally unique storage account name for Terraform state."
  type        = string
}

variable "storage_container_name" {
  description = "Private blob container for Terraform state."
  type        = string
}
