variable "name" {
  description = "Name of the user-assigned managed identity."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that contains the identity."
  type        = string
}

variable "location" {
  description = "Azure region for the identity."
  type        = string
}