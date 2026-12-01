variable "name" {
  description = "Name of the Container Apps Environment."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the environment."
  type        = string
}

variable "location" {
  description = "Azure region for the environment."
  type        = string
}

variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace."
  type        = string
}

variable "log_retention_days" {
  description = "Log Analytics retention period."
  type        = number
  default     = 30
}

variable "infrastructure_subnet_id" {
  description = "Optional delegated subnet resource ID."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = !var.internal_load_balancer_enabled || var.infrastructure_subnet_id != null
    error_message = "An infrastructure subnet ID is required when internal load balancing is enabled."
  }
}

variable "internal_load_balancer_enabled" {
  description = "Whether the environment uses an internal load balancer."
  type        = bool
  default     = false
}
