resource "random_id" "KeyVaultName" {
  byte_length = 4
}

#Creamos el KeyVault
resource "azurerm_key_vault" "centralkeyvault" {
  name  = "kvdemocentral-${local.enviromentletter}-${local.regioncode}"
  #name  = "ctrkvfw${lower(random_id.KeyVaultName.id)}-${local.enviromentletter}-${local.regioncode}"
  location            = local.location
  resource_group_name = local.resource_group_name
  enabled_for_disk_encryption = false
  tenant_id                   = var.TENANTID
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false
  sku_name = "standard"
  rbac_authorization_enabled = true
}

resource "azurerm_private_endpoint" "kv_private_endpoint" {
  name                = "pe-kv-${local.enviromentletter}-${local.regioncode}"
  location            = local.location
  resource_group_name = local.resource_group_name

  subnet_id = module.subnet_vnet_shared_infrastructure.subnet_id  # Subnet compartida para infraestructura
  
  private_service_connection {
    name                           = "psc-kv-${local.enviromentletter}-${local.regioncode}"
    private_connection_resource_id = azurerm_key_vault.centralkeyvault.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "kv-dns-group"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.dnsprivatezone["privatelink.vaultcore.azure.net"].id
    ]
  }

  tags = var.defaulttags
}

# Get certificate secret from Key Vault
data "azurerm_key_vault_secret" "wildcard_cert" {
  name         = "wildcard-sbsconsulting-pfx"
  key_vault_id = azurerm_key_vault.centralkeyvault.id

  depends_on = [
    azurerm_role_assignment.appgw_kv_secrets,
    azurerm_role_assignment.appgw_kv_certificates
  ]
}

# Output Key Vault ID
output "key_vault_id" {
  value       = azurerm_key_vault.centralkeyvault.id
  description = "ID of the Key Vault"
}

output "key_vault_uri" {
  value       = azurerm_key_vault.centralkeyvault.vault_uri
  description = "URI of the Key Vault"
}

/* resource "azurerm_key_vault_access_policy" "KeyVault_management" {
  key_vault_id = azurerm_key_vault.centralkeyvault.id
  tenant_id = var.TENANTID
  object_id = var.USERNAME

  certificate_permissions = [
    "Get",
    "List",
    "Delete",
    "Create",
    "Import",
    "Update",
    "ManageContacts",
    "GetIssuers",
    "ListIssuers",
    "SetIssuers",
    "DeleteIssuers",
    "ManageIssuers",
    "Recover",
    "Purge"
  ]

  key_permissions = [
    "Get",
    "List",
    "Delete",
    "Create",
    "Import",
    "Update",
    "Backup",
    "Restore",
    "Recover",
    "Purge",
  ]
  
  secret_permissions = [
    "Get",
    "List",
    "Delete",
    "Set",
    "Backup",
    "Restore",
    "Recover",
    "Purge",
  ]

} */
