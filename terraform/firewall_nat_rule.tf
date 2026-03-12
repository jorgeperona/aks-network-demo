locals {
  source_addresses_firewall = ["176.56.114.68/32","78.30.8.163/32"]
}

output "firewall_pip_address" {
  value = data.azurerm_public_ip.firewall-pip-data.ip_address
}

resource "azurerm_firewall_policy_rule_collection_group" "firewall_rule_collection_nat" {
  name               = "Nat_Collection_Group"
  firewall_policy_id = azurerm_firewall_policy.central-firewall-policy.id
  priority           = 3000

  nat_rule_collection {
    name     = "NAT_SSH"
    priority = 300
    action   = "Dnat"
  
    rule {
      name                = "vmsharedlinux-ssh"
      protocols           = ["TCP"]
      source_addresses    = local.source_addresses_firewall
      destination_address = data.azurerm_public_ip.firewall-pip-data.ip_address
      destination_ports   = ["8027"]
      translated_address  = var.ip-vm-sharedlinux[local.enviromentletter]
      translated_port     = "22"
    }
  }
}