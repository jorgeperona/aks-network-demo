resource "azurerm_network_security_group" "this" {
  count               = var.enable_nsg ? 1 : 0
  name                = var.nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name
  
  # No inline security_rule blocks - manage all rules externally with azurerm_network_security_rule
}

resource "azurerm_network_security_rule" "default_rule" {
  count                       = var.enable_nsg ? 1 : 0
  name                        = var.nsg_rule_deny ? "deny_all" : "allow_all"
  priority                    = 4096
  direction                   = "Inbound"
  access                      = var.nsg_rule_deny ? "Deny" : "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.this[0].name
}

resource "azurerm_subnet_network_security_group_association" "this" {
  count                     = var.enable_nsg ? 1 : 0
  subnet_id                 = azurerm_subnet.this.id
  network_security_group_id = azurerm_network_security_group.this[0].id
}
