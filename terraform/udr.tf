output "firewall-private-ip-address" {
  value = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
}
##UDR Spoke1
resource "azurerm_route_table" "udr-spoke1" {
  name                          = "udr-spoke1-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = true

  route {
    name                   = "default_0.0.0.0_0"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name           = "To_Spoke1"
    address_prefix = var.vnet-spoke1[local.enviromentletter][0]
    next_hop_type  = "VnetLocal"
  }

  route {
    name                   = "ToShared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "ToHUB_Infrastructure"
    address_prefix         = var.infrastructure-snet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_Overlay"
    address_prefix         = var.vnet-aks-overlay[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_PodSubnet"
    address_prefix         = var.vnet-aks-podsubnet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  # route {
  #     name           = "To_P2S"
  #     address_prefix = "${var.spoke1-vpn-p2s[local.enviromentletter]}"                  
  #     next_hop_type  = "VirtualAppliance"
  #     next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  # }
}

resource "azurerm_subnet_route_table_association" "udr-spoke1-association-snet1" {
  subnet_id      = module.subnet_vnet_spoke1_snet1.subnet_id
  route_table_id = azurerm_route_table.udr-spoke1.id
}

##UDR Spoke2
resource "azurerm_route_table" "udr-spoke2" {
  name                          = "udr-spoke2-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = false

  route {
    name                   = "default_0.0.0.0_0"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name           = "To_Spoke2"
    address_prefix = var.vnet-spoke2[local.enviromentletter][0]
    next_hop_type  = "VnetLocal"
  }

  route {
    name                   = "ToShared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "ToHUB_Infrastructure"
    address_prefix         = var.infrastructure-snet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_P2S"
    address_prefix         = var.spoke1-vpn-p2s[local.enviromentletter]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_Overlay"
    address_prefix         = var.vnet-aks-overlay[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_PodSubnet"
    address_prefix         = var.vnet-aks-podsubnet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "udr-spoke2-association-snet1" {
  subnet_id      = module.subnet_vnet_spoke2_snet1.subnet_id
  route_table_id = azurerm_route_table.udr-spoke2.id
}

resource "azurerm_subnet_route_table_association" "udr-spoke2-association-snet2" {
  subnet_id      = module.subnet_vnet_spoke2_snet2.subnet_id
  route_table_id = azurerm_route_table.udr-spoke2.id
}


##UDR SHARED

resource "azurerm_route_table" "udr-share" {
  name                          = "udr-shared-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = false

  route {
    name                   = "default_0.0.0.0_0"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name           = "To_Shared"
    address_prefix = var.vnet-shared[local.enviromentletter][0]
    next_hop_type  = "VnetLocal"
  }

  route {
    name                   = "ToHUB_Infrastructure"
    address_prefix         = var.infrastructure-snet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_P2S"
    address_prefix         = var.spoke1-vpn-p2s[local.enviromentletter]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_Overlay"
    address_prefix         = var.vnet-aks-overlay[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_PodSubnet"
    address_prefix         = var.vnet-aks-podsubnet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }


}

resource "azurerm_subnet_route_table_association" "udr-shared-association-snet1" {
  subnet_id      = module.subnet_vnet_shared_snet1.subnet_id
  route_table_id = azurerm_route_table.udr-share.id
}

resource "azurerm_subnet_route_table_association" "udr-shared-association-snet2" {
  subnet_id      = module.subnet_vnet_shared_snet2.subnet_id
  route_table_id = azurerm_route_table.udr-share.id
}

resource "azurerm_subnet_route_table_association" "udr-shared-association-infra-snet" {
  subnet_id      = module.subnet_vnet_shared_infrastructure.subnet_id
  route_table_id = azurerm_route_table.udr-share.id
}

##UDR Gateway
resource "azurerm_route_table" "udr-gatewaysubnet" {
  name                          = "udr-gatewaysubnet-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = true

  route {
    name                   = "To_Spoke1"
    address_prefix         = var.vnet-spoke1[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Spoke2"
    address_prefix         = var.vnet-spoke2[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_HUB"
    address_prefix         = var.vnethub[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Shared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_Overlay"
    address_prefix         = var.vnet-aks-overlay[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_PodSubnet"
    address_prefix         = var.vnet-aks-podsubnet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  depends_on = [
    azurerm_firewall.central-firewall
  ]
}

resource "azurerm_subnet_route_table_association" "udr-gatewaysubnet-association" {
  subnet_id      = module.subnet_GatewaySubnet.subnet_id
  route_table_id = azurerm_route_table.udr-gatewaysubnet.id
}

#######

##UDR HUBINfra
resource "azurerm_route_table" "udr-hubinfrasnet" {
  name                          = "udr-hubinfrasnet-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = true

  route {
    name                   = "default_0.0.0.0_0"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Spoke1"
    address_prefix         = var.vnet-spoke1[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Spoke2"
    address_prefix         = var.vnet-spoke2[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Shared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_Overlay"
    address_prefix         = var.vnet-aks-overlay[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_PodSubnet"
    address_prefix         = var.vnet-aks-podsubnet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AI"
    address_prefix         = var.vnet-ai[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  depends_on = [
    azurerm_firewall.central-firewall
  ]
}

resource "azurerm_subnet_route_table_association" "udr-hubinfrasnet-association" {
  subnet_id      = module.subnet_vnethub_infrastructure_snet.subnet_id
  route_table_id = azurerm_route_table.udr-hubinfrasnet.id
}

##UDR Spoke1-Gateway
resource "azurerm_route_table" "udr-spoke1-gatewaysubnet" {
  name                          = "udr-spoke1-gatewaysubnet-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = true

  route {
    name                   = "To_Spoke1"
    address_prefix         = var.vnet-spoke1[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.ip-vm-vmgateway[local.enviromentletter]
  }

  route {
    name                   = "To_Spoke2"
    address_prefix         = var.vnet-spoke2[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.ip-vm-vmgateway[local.enviromentletter]
  }

  route {
    name                   = "To_HUB"
    address_prefix         = var.vnethub[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.ip-vm-vmgateway[local.enviromentletter]
  }

  route {
    name                   = "To_Shared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.ip-vm-vmgateway[local.enviromentletter]
  }

  route {
    name                   = "To_AKS"
    address_prefix         = var.vnet-aks-overlay[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_PodSubnet"
    address_prefix         = var.vnet-aks-podsubnet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  depends_on = [
    azurerm_firewall.central-firewall
  ]
}

resource "azurerm_subnet_route_table_association" "udr-spoke1-gatewaysubnet-association" {
  subnet_id      = module.subnet_vnet_spoke1_gatewaysnet.subnet_id
  route_table_id = azurerm_route_table.udr-spoke1-gatewaysubnet.id
}

##UDR FIREWALL

/* resource "azurerm_route_table" "udr-firewall" {
    name = "udr-firewall-${local.enviromentletter}-${local.regioncode}"
    resource_group_name = "${local.resource_group_name}"           
    location            = "${local.location}" 
    bgp_route_propagation_enabled = false

    route {
        name           = "default_0.0.0.0_0"
        address_prefix = "0.0.0.0/0"
        next_hop_type  = "Internet"
    }
    
    route {
        name           = "To_P2S"
        address_prefix = "${var.spoke1-vpn-p2s[local.enviromentletter]}"                  
        next_hop_type  = "VirtualAppliance"
        next_hop_in_ip_address = "${var.ip-vm-vmgateway[local.enviromentletter]}"
    }

}

resource "azurerm_subnet_route_table_association" "udr-firewall-association" {
  subnet_id      = azurerm_subnet.AzureFirewallSubnet.id
  route_table_id = azurerm_route_table.udr-firewall.id
} */

##UDR AKS Overlay
resource "azurerm_route_table" "udr-aks-overlay" {
  name                          = "udr-aks-overlay-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = true

  route {
    name                   = "default_0.0.0.0_0"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Spoke1"
    address_prefix         = var.vnet-spoke1[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Spoke2"
    address_prefix         = var.vnet-spoke2[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "ToShared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "ToHUB_Infrastructure"
    address_prefix         = var.infrastructure-snet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  # route {
  #     name           = "To_P2S"
  #     address_prefix = "${var.spoke1-vpn-p2s[local.enviromentletter]}"                  
  #     next_hop_type  = "VirtualAppliance"
  #     next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  # }
}

resource "azurerm_subnet_route_table_association" "udr-aks-association-overlay" {
  subnet_id      = module.subnet_vnet_aks_snetaks_overlay.subnet_id
  route_table_id = azurerm_route_table.udr-aks-overlay.id
}

resource "azurerm_subnet_route_table_association" "udr-aks-association-snetilb-overlay" {
  subnet_id      = module.subnet_vnet_aks_snetaksilb_overlay.subnet_id
  route_table_id = azurerm_route_table.udr-aks-overlay.id
}

resource "azurerm_subnet_route_table_association" "udr-aks-association-infra-overlay" {
  subnet_id      = module.subnet_vnet_aks_infra_overlay.subnet_id
  route_table_id = azurerm_route_table.udr-aks-overlay.id
}

##UDR AKS PodSubnet
resource "azurerm_route_table" "udr-aks-podsubnet" {
  name                          = "udr-aks-podsubnet-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = true

  route {
    name                   = "default_0.0.0.0_0"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Spoke1"
    address_prefix         = var.vnet-spoke1[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_Spoke2"
    address_prefix         = var.vnet-spoke2[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "ToShared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "ToHUB_Infrastructure"
    address_prefix         = var.infrastructure-snet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  # route {
  #     name           = "To_P2S"
  #     address_prefix = "${var.spoke1-vpn-p2s[local.enviromentletter]}"                  
  #     next_hop_type  = "VirtualAppliance"
  #     next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  # }
}



resource "azurerm_subnet_route_table_association" "udr-aks-association-podsubnet" {
  subnet_id      = module.subnet_vnet_aks_snetaks_podsubnet.subnet_id
  route_table_id = azurerm_route_table.udr-aks-podsubnet.id
}

resource "azurerm_subnet_route_table_association" "udr-aks-association-snetilb-podsubnet" {
  subnet_id      = module.subnet_vnet_aks_snetaksilb_podsubnet.subnet_id
  route_table_id = azurerm_route_table.udr-aks-podsubnet.id
}

resource "azurerm_subnet_route_table_association" "udr-aks-association-infra-podsubnet" {
  subnet_id      = module.subnet_vnet_aks_infra_podsubnet.subnet_id
  route_table_id = azurerm_route_table.udr-aks-podsubnet.id
}


#### AI UDR

##UDR AI VNET
resource "azurerm_route_table" "udr-ai" {
  name                          = "udr-ai-${local.enviromentletter}-${local.regioncode}"
  resource_group_name           = local.resource_group_name
  location                      = local.location
  bgp_route_propagation_enabled = false

  route {
    name                   = "default_0.0.0.0_0"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name           = "To_Spoke2"
    address_prefix = var.vnet-spoke2[local.enviromentletter][0]
    next_hop_type  = "VnetLocal"
  }

  route {
    name                   = "ToShared"
    address_prefix         = var.vnet-shared[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "ToHUB_Infrastructure"
    address_prefix         = var.infrastructure-snet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_P2S"
    address_prefix         = var.spoke1-vpn-p2s[local.enviromentletter]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_Overlay"
    address_prefix         = var.vnet-aks-overlay[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "To_AKS_PodSubnet"
    address_prefix         = var.vnet-aks-podsubnet[local.enviromentletter][0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = data.azurerm_firewall.central-firewall-data.ip_configuration[0].private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "udr-ai-apim-association-snet" {
  subnet_id      = module.subnet_vnet_ai_apim_snet.subnet_id
  route_table_id = azurerm_route_table.udr-ai.id
}

resource "azurerm_subnet_route_table_association" "udr-ai-agent-association-snet" {
  subnet_id      = module.subnet_vnet_ai_agent_snet.subnet_id
  route_table_id = azurerm_route_table.udr-ai.id
}

resource "azurerm_subnet_route_table_association" "udr-ai-pe-association-snet" {
  subnet_id      = module.subnet_vnet_ai_pe.subnet_id
  route_table_id = azurerm_route_table.udr-ai.id
}

resource "azurerm_subnet_route_table_association" "udr-ai-aca-association-snet" {
  subnet_id      = module.subnet_vnet_ai_aca_env_snet.subnet_id
  route_table_id = azurerm_route_table.udr-ai.id
}

resource "azurerm_subnet_route_table_association" "udr-ai-infrastructure-snet" {
  subnet_id      = module.subnet_vnet_ai_infrastructure_snet.subnet_id
  route_table_id = azurerm_route_table.udr-ai.id
}

