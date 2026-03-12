resource "azurerm_firewall_policy_rule_collection_group" "firewall_rule_collection_network" {
  name               = "Network_Collection_Group"
  firewall_policy_id = azurerm_firewall_policy.central-firewall-policy.id
  priority           = 1000

  network_rule_collection {
    name     = "Allow_All_Network"
    priority = 5000
    action   = "Allow"
    rule {
      name                  = "Allow_Spoke1_To_Shared"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-spoke1[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-shared[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_Spoke2_To_Shared"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-spoke2[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-shared[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_Spoke1_To_IA"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-spoke1[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-ai[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_Spoke2_To_IA"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-spoke2[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-ai[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_IA_To_Spoke1"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-ai[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-spoke1[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_IA_To_Spoke2"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-ai[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-spoke2[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_Shared_To_Spoke1"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-shared[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-spoke1[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_Shared_To_Spoke2"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.vnet-shared[local.enviromentletter][0]}"]
      destination_addresses = ["${var.vnet-spoke2[local.enviromentletter][0]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_P2S_Out"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["*"]
      destination_addresses = ["${var.spoke1-vpn-p2s[local.enviromentletter]}"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_P2S_In"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["${var.spoke1-vpn-p2s[local.enviromentletter]}"]
      destination_addresses = ["*"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_VPN_Home_In"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["192.168.200.0/24"]
      destination_addresses = ["*"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "Allow_VPN_Home_Out"
      protocols             = ["Any"] #[Any TCP UDP ICMP]
      source_addresses      = ["*"]
      destination_addresses = ["192.168.200.0/24"]
      destination_ports     = ["*"]
    }
    
    rule {
         name                  = "Permit_All_2"
         protocols             = ["Any"] #[Any TCP UDP ICMP]
         source_addresses      = ["*"]
         destination_addresses = ["*"]
         destination_ports     = ["*"]
    }

    # rule {
    #     name                  = "Permit_All_3"
    #     protocols             = ["Any"] #[Any TCP UDP ICMP]
    #     source_addresses      = ["*"]
    #     destination_addresses = ["*"]
    #     destination_ports     = ["*"]
    # }
  }
}