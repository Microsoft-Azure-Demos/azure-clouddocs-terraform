output "acr_pull_role_assignment_id" {
  description = "Resource ID of the AcrPull assignment."
  value       = azurerm_role_assignment.acr_pull.id
}

output "storage_data_role_assignment_id" {
  description = "Resource ID of the Storage Blob Data Contributor assignment."
  value       = azurerm_role_assignment.storage_blob_data_contributor.id
}