resource "azurerm_private_dns_a_record" "vmshared1" {
  name                = "vmshared1${local.enviromentletter}"
  zone_name           = azurerm_private_dns_zone.dnsdomainname.name
  resource_group_name = local.resource_group_name
  ttl                 = 5
  records             = ["${var.ip-vm-shared[local.enviromentletter]}"]
}

resource "azurerm_private_dns_a_record" "vmspoke1" {
  name                = "vmspoke1${local.enviromentletter}"
  zone_name           = azurerm_private_dns_zone.dnsdomainname.name
  resource_group_name = local.resource_group_name
  ttl                 = 5
  records             = ["${var.ip-vm-spoke1[local.enviromentletter]}"]
}

resource "azurerm_private_dns_a_record" "vmspoke2" {
  name                = "vmspoke2${local.enviromentletter}"
  zone_name           = azurerm_private_dns_zone.dnsdomainname.name
  resource_group_name = local.resource_group_name
  ttl                 = 5
  records             = ["${var.ip-vm-spoke2[local.enviromentletter]}"]
}

resource "azurerm_private_dns_a_record" "vmiawinpro" {
  name                = "vmiawin${local.enviromentletter}"
  zone_name           = azurerm_private_dns_zone.dnsdomainname.name
  resource_group_name = local.resource_group_name
  ttl                 = 5
  records             = ["${var.ip-vm-ia-win[local.enviromentletter]}"]
}