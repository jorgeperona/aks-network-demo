resource "azurerm_container_registry" "ksdemolab-acr" {
  name                = "aksdemolab${local.enviromentletter}${local.regioncode}"
  resource_group_name = local.resource_group_name
  location            = local.location
  sku                 = "Basic"
  admin_enabled       = false

  tags = var.defaulttags
}