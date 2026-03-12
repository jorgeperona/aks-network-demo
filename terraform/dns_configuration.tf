#----------------------------------------
#REGISTER DNS ZONE
#----------------------------------------
resource "azurerm_private_dns_zone" "dnsdomainname" {
  name                = var.dnsdomainname
  resource_group_name = local.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dnsdomainname-hub_vnet-link" {
  name                  = "${var.dnsdomainname}-hub-link"
  resource_group_name   = local.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dnsdomainname.name
  virtual_network_id    = azurerm_virtual_network.vnethub.id
}

#----------------------------------------
#DNS PRIVATE RESOLVER
#----------------------------------------
resource "azurerm_private_dns_resolver" "central-dns-private-resolver" {
  name                = "central-dns-resolver-${local.enviromentletter}-${local.regioncode}"
  resource_group_name = local.resource_group_name
  location            = local.location
  virtual_network_id  = azurerm_virtual_network.vnethub.id
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "central-dns-inboundendpoint" {
  name                    = "central-dns-inboundendpoint-${local.enviromentletter}-${local.regioncode}"
  location                = local.location
  private_dns_resolver_id = azurerm_private_dns_resolver.central-dns-private-resolver.id

  ip_configurations {
    private_ip_allocation_method = "Static"
    subnet_id                    = module.subnet_dns_inbound.subnet_id
    private_ip_address           = var.dnsserver[local.enviromentletter][0]
  }
}

/* resource "azurerm_private_dns_resolver_outbound_endpoint" "central-dns-outboundendpoint" {
    name =  "central-dns-outboundendpoint-${local.enviromentletter}-${local.regioncode}"    
    location            = "${local.location}" 
    private_dns_resolver_id = azurerm_private_dns_resolver.central-dns-private-resolver.id
    subnet_id               = module.subnet_dns_outbound.subnet_id
}

resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" "sbsconsulting-ruleset" {
    name =  "sbsconsulting-es-${local.enviromentletter}-${local.regioncode}"
    resource_group_name = "${local.resource_group_name}"        
    location            = "${local.location}" 
    private_dns_resolver_outbound_endpoint_ids = [azurerm_private_dns_resolver_outbound_endpoint.sbsconsulting-es-outboundendpoint.id] 
} 

resource "azurerm_private_dns_resolver_virtual_network_link" "dnsresolverlinktohub" {
    name =  "sbsconsulting-es-${local.enviromentletter}-${local.regioncode}"    
    dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.sbsconsulting-ruleset.id
    virtual_network_id        = azurerm_virtual_network.vnethub.id
}*/

#----------------------------------------
#DNS PRIVATE ZONES
#----------------------------------------
resource "azurerm_private_dns_zone" "dnsprivatezone" {
  for_each            = local.private_dns_zones
  name                = each.value
  resource_group_name = local.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dnsprivatezone-link" {
  for_each              = local.private_dns_zones
  name                  = azurerm_virtual_network.vnethub.name
  resource_group_name   = local.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dnsprivatezone[each.value].name
  virtual_network_id    = azurerm_virtual_network.vnethub.id
}