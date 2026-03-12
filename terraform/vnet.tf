#Create Virtual Network HUB
resource "azurerm_virtual_network" "vnethub" {
  name                = "vnet-hub-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  address_space       = var.vnethub[local.enviromentletter]
  location            = local.location
  dns_servers         = var.dnsserver[local.enviromentletter]
  tags                = var.defaulttags
}

##VNET HUB Subnets

module "subnet_AzureFirewallSubnet" {
  source               = "./modules/subnet"
  name                 = "AzureFirewallSubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.firewallsnet[local.enviromentletter]
  nsg_name             = "nsg-AzureFirewallSubnet"
  location             = local.location
  enable_nsg           = false
}

module "subnet_AzureFirewallManagementSubnet" {
  source               = "./modules/subnet"
  name                 = "AzureFirewallManagementSubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.AzureFirewallManagementSubnet[local.enviromentletter]
  nsg_name             = "nsg-AzureFirewallManagementSubnet"
  location             = local.location
  enable_nsg           = false
}

module "subnet_GatewaySubnet" {
  source               = "./modules/subnet"
  name                 = "GatewaySubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.gatewaysnet[local.enviromentletter]
  nsg_name             = "nsg-GatewaySubnet"
  location             = local.location
  enable_nsg           = false
}

module "subnet_AzureBastionSubnet" {
  source               = "./modules/subnet"
  name                 = "AzureBastionSubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.bastionsnet[local.enviromentletter]
  nsg_name             = "nsg-AzureBastionSubnet"
  location             = local.location
  enable_nsg           = false
}

module "subnet_ApplicationGatewaySnet" {
  source               = "./modules/subnet"
  name                 = "ApplicationGatewaySnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.ApplicationGatewaySnet[local.enviromentletter]
  nsg_name             = "nsg-ApplicationGatewaySnet"
  location             = local.location
  enable_nsg           = false
}

module "subnet_vnethub_infrastructure_snet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-hub-${local.enviromentletter}-${local.regioncode}-infrastructure"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.infrastructure-snet[local.enviromentletter]
  nsg_name             = "nsg-vnethub-infrastructure-snet"
  location             = local.location
}

module "subnet_dns_inbound" {
  source               = "./modules/subnet"
  name                 = "dns-inbound"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.dns-inbound[local.enviromentletter]
  nsg_name             = "nsg-dns-inbound"
  location             = local.location

  delegation = {
    name                    = "Microsoft.Network.dnsResolvers"
    service_delegation_name = "Microsoft.Network/dnsResolvers"
    actions                 = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
  }
}

module "subnet_dns_outbound" {
  source               = "./modules/subnet"
  name                 = "dns-outbound"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnethub.name
  address_prefixes     = var.dns-outbound[local.enviromentletter]
  nsg_name             = "nsg-dns-outbound"
  location             = local.location
  delegation = {
    name                    = "Microsoft.Network.dnsResolvers"
    service_delegation_name = "Microsoft.Network/dnsResolvers"
    actions                 = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
  }
}

#Create Virtual Network Spoke1
resource "azurerm_virtual_network" "vnet-spoke1" {
  name                = "vnet-spoke1-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  address_space       = var.vnet-spoke1[local.enviromentletter]
  location            = local.location
  dns_servers         = var.dnsserver[local.enviromentletter]
  tags                = var.defaulttags
}

module "subnet_vnet_spoke1_gatewaysnet" {
  source               = "./modules/subnet"
  name                 = "GatewaySubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-spoke1.name
  address_prefixes     = var.vnet-spoke1-gatewaysnet[local.enviromentletter]
  nsg_name             = "nsg-vnet-spoke1-gatewaysnet"
  location             = local.location
  enable_nsg           = false
}

module "subnet_vnet_spoke1_snet1" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-spoke1-${local.enviromentletter}-${local.regioncode}-snet1"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-spoke1.name
  address_prefixes     = var.vnet-spoke1-snet1[local.enviromentletter]
  nsg_name             = "nsg-vnet-spoke1-snet1"
  location             = local.location
  enable_nsg           = true
}


#Create Virtual Network Spoke2
resource "azurerm_virtual_network" "vnet-spoke2" {
  name                = "vnet-spoke2-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  address_space       = var.vnet-spoke2[local.enviromentletter]
  location            = local.location
  dns_servers         = var.dnsserver[local.enviromentletter]
  tags                = var.defaulttags
}

module "subnet_vnet_spoke2_gatewaysnet" {
  source               = "./modules/subnet"
  name                 = "GatewaySubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-spoke2.name
  address_prefixes     = var.vnet-spoke2-gatewaysnet[local.enviromentletter]
  nsg_name             = "nsg-vnet-spoke2-gatewaysnet"
  location             = local.location
  enable_nsg           = false
}

module "subnet_vnet_spoke2_snet1" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-spoke2-${local.enviromentletter}-${local.regioncode}-snet1"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-spoke2.name
  address_prefixes     = var.vnet-spoke2-snet1[local.enviromentletter]
  nsg_name             = "nsg-vnet-spoke2-snet1"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_spoke2_snet2" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-spoke2-${local.enviromentletter}-${local.regioncode}-snet2"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-spoke2.name
  address_prefixes     = var.vnet-spoke2-snet2[local.enviromentletter]
  nsg_name             = "nsg-vnet-spoke2-snet2"
  location             = local.location
  enable_nsg           = true
  delegation = {
    name                    = "appservice-delegation"
    service_delegation_name = "Microsoft.Web/serverFarms"
    actions                 = ["Microsoft.Network/virtualNetworks/subnets/action"]
  }
}

module "subnet_vnet_spoke2_snet3" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-spoke2-${local.enviromentletter}-${local.regioncode}-snet3"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-spoke2.name
  address_prefixes     = var.vnet-spoke2-snet3[local.enviromentletter]
  nsg_name             = "nsg-vnet-spoke2-snet3"
  location             = local.location
  enable_nsg           = true
}

#Create Virtual Network Shared
resource "azurerm_virtual_network" "vnet-shared" {
  name                = "vnet-shared-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  address_space       = var.vnet-shared[local.enviromentletter]
  location            = local.location
  dns_servers         = var.dnsserver[local.enviromentletter]
  tags                = var.defaulttags

}

module "subnet_vnet_shared_snet1" {
  source               = "./modules/subnet"
  name                 = "subnet-vnet-shared-${local.enviromentletter}-${local.regioncode}-snet1"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-shared.name
  address_prefixes     = var.vnet-shared-snet1[local.enviromentletter]
  nsg_name             = "nsg-vnet-shared-snet1"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_shared_snet2" {
  source               = "./modules/subnet"
  name                 = "subnet-vnet-shared-${local.enviromentletter}-${local.regioncode}-snet2"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-shared.name
  address_prefixes     = var.vnet-shared-snet2[local.enviromentletter]
  nsg_name             = "nsg-vnet-shared-snet2"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_shared_infrastructure" {
  source               = "./modules/subnet"
  name                 = "subnet-vnet-shared-${local.enviromentletter}-${local.regioncode}-infrastructure"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-shared.name
  address_prefixes     = var.vnet-shared-infra-snet[local.enviromentletter]
  nsg_name             = "nsg-vnet-shared-infra-snet"
  location             = local.location
  enable_nsg           = true
}


#Create Virtual Network AKS Overlay
resource "azurerm_virtual_network" "vnet-aks-overlay" {
  name                = "vnet-aks-overlay-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  address_space       = var.vnet-aks-overlay[local.enviromentletter]
  location            = local.location
  dns_servers         = var.dnsserver[local.enviromentletter]
  tags                = var.defaulttags
}

module "subnet_vnet_aks_snetaks_overlay" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-aks-overlay"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-overlay.name
  address_prefixes     = var.vnet-aks-snetaks-overlay[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-snetaks-overlay"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_aks_snetaksilb_overlay" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-aksilb-overlay"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-overlay.name
  address_prefixes     = var.vnet-aks-snetaksilb-overlay[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-snetaksilb-overlay"
  location             = local.location
}

module "subnet_vnet_aks_snetagfc_overlay" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-agfc-overlay"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-overlay.name
  address_prefixes     = var.vnet-aks-snetagfc-overlay[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-snetagfc-overlay"
  location             = local.location
}

module "subnet_vnet_aks_infra_overlay" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-infra-overlay"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-overlay.name
  address_prefixes     = var.vnet-aks-infra-overlay[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-infra-overlay"
  location             = local.location
}

#Create Virtual Network AKS Pod Subnet
resource "azurerm_virtual_network" "vnet-aks-podsubnet" {
  name                = "vnet-aks-podsubnet-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  address_space       = var.vnet-aks-podsubnet[local.enviromentletter]
  location            = local.location
  dns_servers         = var.dnsserver[local.enviromentletter]
  tags                = var.defaulttags
}

module "subnet_vnet_aks_snetaks_podsubnet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-aks-podsubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-podsubnet.name
  address_prefixes     = var.vnet-aks-snetaks-podsubnet[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-snetaks-podsubnet"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_aks_snetaksilb_podsubnet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-aksilb-podsubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-podsubnet.name
  address_prefixes     = var.vnet-aks-snetaksilb-podsubnet[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-snetaksilb-podsubnet"
  location             = local.location
}

module "subnet_vnet_aks_snetagfc_podsubnet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-agfc"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-podsubnet.name
  address_prefixes     = var.vnet-aks-snetagfc-podsubnet[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-snetagfc"
  location             = local.location
}

module "subnet_vnet_aks_infra_podsubnet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-aks-${local.enviromentletter}-${local.regioncode}-infra-podsubnet"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-aks-podsubnet.name
  address_prefixes     = var.vnet-aks-infra-podsubnet[local.enviromentletter]
  nsg_name             = "nsg-vnet-aks-infra-podsubnet"
  location             = local.location
}

#Create Virtual Network AI
resource "azurerm_virtual_network" "vnet-ai" {
  name                = "vnet-ai-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  address_space       = var.vnet-ai[local.enviromentletter]
  location            = local.location
  dns_servers         = var.dnsserver[local.enviromentletter]
  tags                = var.defaulttags
}

module "subnet_vnet_ai_apim_snet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-ai-${local.enviromentletter}-${local.regioncode}-apim"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-ai.name
  address_prefixes     = var.vnet-ai-apim-snet[local.enviromentletter]
  nsg_name             = "nsg-vnet-ai-apim-snet"
  location             = local.location
  enable_nsg           = true
/*   delegation = {
    name                    = "apim-delegation"
    service_delegation_name = "Microsoft.ApiManagement/service"
    actions = [
      "Microsoft.Network/virtualNetworks/subnets/join/action",
      "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action"
    ]
  } */
}

module "subnet_vnet_ai_agent_snet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-ai-${local.enviromentletter}-${local.regioncode}-agent"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-ai.name
  address_prefixes     = var.vnet-ai-agent-snet[local.enviromentletter]
  nsg_name             = "nsg-vnet-ai-agent-snet"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_ai_pe" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-ai-${local.enviromentletter}-${local.regioncode}-pe"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-ai.name
  address_prefixes     = var.vnet-ai-pe[local.enviromentletter]
  nsg_name             = "nsg-vnet-ai-pe"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_ai_aca_env_snet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-ai-${local.enviromentletter}-${local.regioncode}-aca-env"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-ai.name
  address_prefixes     = var.vnet-ai-aca-env-snet[local.enviromentletter]
  nsg_name             = "nsg-vnet-ai-aca-env-snet"
  location             = local.location
  enable_nsg           = true
}

module "subnet_vnet_ai_infrastructure_snet" {
  source               = "./modules/subnet"
  name                 = "snet-vnet-ai-${local.enviromentletter}-${local.regioncode}-infrastructure"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet-ai.name
  address_prefixes     = var.vnet-ai-infrastructure-snet[local.enviromentletter]
  nsg_name             = "nsg-vnet-ai-infrastructure-snet"
  location             = local.location
  enable_nsg           = true
}