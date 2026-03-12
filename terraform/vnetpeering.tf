data "azurerm_virtual_network" "vnethub" {
  #provider ="azurerm.hub"
  name                = "vnet-hub-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  depends_on = [
  azurerm_virtual_network.vnethub]
}
data "azurerm_virtual_network" "vnet-spoke1" {
  name                = "vnet-spoke1-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  depends_on = [
  azurerm_virtual_network.vnet-spoke1]
}

data "azurerm_virtual_network" "vnet-spoke2" {
  name                = "vnet-spoke2-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  depends_on = [
  azurerm_virtual_network.vnet-spoke2]
}

data "azurerm_virtual_network" "vnet-shared" {
  name                = "vnet-shared-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  depends_on = [
  azurerm_virtual_network.vnet-shared]
}

data "azurerm_virtual_network" "vnet-aks-overlay" {
  name                = "vnet-aks-overlay-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  depends_on = [
  azurerm_virtual_network.vnet-aks-overlay]
}

data "azurerm_virtual_network" "vnet-aks-podsubnet" {
  name                = "vnet-aks-podsubnet-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  depends_on = [
  azurerm_virtual_network.vnet-aks-podsubnet]
}

data "azurerm_virtual_network" "vnet-ai" {
  name                = "vnet-ai-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  depends_on = [
  azurerm_virtual_network.vnet-ai]
}


#Creamos el peering vnethub-vnetspoke1
resource "azurerm_virtual_network_peering" "peering-vnethub-vnetspoke1" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnethub.name}-${data.azurerm_virtual_network.vnet-spoke1.name}"
  resource_group_name          = data.azurerm_virtual_network.vnethub.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnethub.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnet-spoke1.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-spoke1]
}

resource "azurerm_virtual_network_peering" "peering-vnetspoke1-vnethub" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnet-spoke1.name}-${data.azurerm_virtual_network.vnethub.name}"
  resource_group_name          = data.azurerm_virtual_network.vnet-spoke1.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnet-spoke1.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnethub.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-spoke1]
}


#Creamos el peering vnethub-vnetspoke2
resource "azurerm_virtual_network_peering" "peering-vnethub-vnetspoke2" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnethub.name}-${data.azurerm_virtual_network.vnet-spoke2.name}"
  resource_group_name          = data.azurerm_virtual_network.vnethub.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnethub.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnet-spoke2.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-spoke2]
}

resource "azurerm_virtual_network_peering" "peering-vnetspoke2-vnethub" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnet-spoke2.name}-${data.azurerm_virtual_network.vnethub.name}"
  resource_group_name          = data.azurerm_virtual_network.vnet-spoke2.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnet-spoke2.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnethub.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-spoke2]
}

#Creamos el peering vnethub-vnetshared
resource "azurerm_virtual_network_peering" "peering-vnethub-vnetshared" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnethub.name}-${data.azurerm_virtual_network.vnet-shared.name}"
  resource_group_name          = data.azurerm_virtual_network.vnethub.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnethub.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnet-shared.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-shared]
}

resource "azurerm_virtual_network_peering" "peering-vnetshared-vnethub" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnet-shared.name}-${data.azurerm_virtual_network.vnethub.name}"
  resource_group_name          = data.azurerm_virtual_network.vnet-shared.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnet-shared.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnethub.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-shared]
}


#Creamos el peering vnethub-vnetaks-overlay
resource "azurerm_virtual_network_peering" "peering-vnethub-vnetaks-overlay" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnethub.name}-${data.azurerm_virtual_network.vnet-aks-overlay.name}"
  resource_group_name          = data.azurerm_virtual_network.vnethub.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnethub.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnet-aks-overlay.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-aks-overlay]
}

resource "azurerm_virtual_network_peering" "peering-vnetaks-overlay-vnethub" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnet-aks-overlay.name}-${data.azurerm_virtual_network.vnethub.name}"
  resource_group_name          = data.azurerm_virtual_network.vnet-aks-overlay.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnet-aks-overlay.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnethub.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-aks-overlay]
}

#Creamos el peering vnethub-vnetaks-podsubnet
resource "azurerm_virtual_network_peering" "peering-vnethub-vnetaks-podsubnet" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnethub.name}-${data.azurerm_virtual_network.vnet-aks-podsubnet.name}"
  resource_group_name          = data.azurerm_virtual_network.vnethub.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnethub.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnet-aks-podsubnet.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-aks-podsubnet]
}

resource "azurerm_virtual_network_peering" "peering-vnetaks-podsubnet-vnethub" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnet-aks-podsubnet.name}-${data.azurerm_virtual_network.vnethub.name}"
  resource_group_name          = data.azurerm_virtual_network.vnet-aks-podsubnet.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnet-aks-podsubnet.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnethub.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-aks-podsubnet]
}

#Creamos el peering vnethub-vnetai
resource "azurerm_virtual_network_peering" "peering-vnethub-vnetai" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnethub.name}-${data.azurerm_virtual_network.vnet-ai.name}"
  resource_group_name          = data.azurerm_virtual_network.vnethub.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnethub.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnet-ai.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-ai]
}

resource "azurerm_virtual_network_peering" "peering-vnetai-vnethub" {
  #provider ="azurerm.hub"
  name                         = "${data.azurerm_virtual_network.vnet-ai.name}-${data.azurerm_virtual_network.vnethub.name}"
  resource_group_name          = data.azurerm_virtual_network.vnet-ai.resource_group_name
  virtual_network_name         = data.azurerm_virtual_network.vnet-ai.name
  remote_virtual_network_id    = data.azurerm_virtual_network.vnethub.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
  depends_on = [
    azurerm_virtual_network.vnethub,
  azurerm_virtual_network.vnet-ai]
}