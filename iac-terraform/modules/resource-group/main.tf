
resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.selected_region

  lifecycle {
    prevent_destroy = false
  }
}