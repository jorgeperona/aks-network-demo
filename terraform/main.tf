resource "azurerm_resource_group" "rg" {
    name     = local.resource_group_name
    location = local.location
    tags     = var.defaulttags

    lifecycle {
        prevent_destroy = false
        ignore_changes  = [tags]
    }
}