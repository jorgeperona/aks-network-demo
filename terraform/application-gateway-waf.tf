locals {
  ssl-certificate-name = "wildcard-midominio-com"
  hostname = "xxx.midominio.com"
  hostprobe = "hostprobe-midominio-com"
}
# User Assigned Managed Identity for Application Gateway
resource "azurerm_user_assigned_identity" "appgw_identity" {
  name                = "id-appgw-demowaf-${local.enviromentletter}-${local.regioncode}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  tags = var.defaulttags
}

# RBAC Role Assignment - Key Vault Secrets User - Application Gateway
resource "azurerm_role_assignment" "appgw_kv_secrets" {
  scope                = azurerm_key_vault.centralkeyvault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.appgw_identity.principal_id
}

# RBAC Role Assignment - Key Vault Certificate User
resource "azurerm_role_assignment" "appgw_kv_certificates" {
  scope                = azurerm_key_vault.centralkeyvault.id
  role_definition_name = "Key Vault Certificate User"
  principal_id         = azurerm_user_assigned_identity.appgw_identity.principal_id
}

resource "azurerm_network_security_group" "waf_nsg" {
    name                = "nsg-gateway-${local.enviromentletter}-${local.regioncode}"
    location            = local.location
    resource_group_name = local.resource_group_name

    # Allow HTTPS from Internet
    security_rule {
        name                       = "AllowHTTPSInbound"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "Internet"
        destination_address_prefix = "*"
    }

    # Allow HTTP from Internet
    security_rule {
        name                       = "AllowHTTPInbound"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "Internet"
        destination_address_prefix = "*"
    }

    # Allow Gateway Manager (Required for Application Gateway v2)
    security_rule {
        name                       = "AllowGatewayManager"
        priority                   = 120
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "65200-65535"
        source_address_prefix      = "GatewayManager"
        destination_address_prefix = "*"
    }

    # Allow Azure Load Balancer (Required for health probes)
    security_rule {
    name                       = "AllowAzureLoadBalancer"
    priority                   = 130
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
    }

  
    tags = var.defaulttags
}

# Diagnostic Settings for Application Gateway
resource "azurerm_monitor_diagnostic_setting" "appgw_diag" {
  name               = "appgw-diagnostics"
  target_resource_id = azurerm_application_gateway.appgw.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.firewall-log_analytics_workspace.id

  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }
  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }
}

# Associate NSG with WAF subnet
resource "azurerm_subnet_network_security_group_association" "waf_nsg_assoc" {
  subnet_id                 = module.subnet_ApplicationGatewaySnet.subnet_id
  network_security_group_id = azurerm_network_security_group.waf_nsg.id
}

# Public IP for Application Gateway
resource "azurerm_public_ip" "appgw_pip" {
  name                = "pip-appgw-agent-demo-eu"
  location            = local.location
  resource_group_name = local.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = "aks-demo"

  tags = var.defaulttags
}

# WAF Policy
resource "azurerm_web_application_firewall_policy" "waf_policy" {
  name                = "wafpolicy-${local.enviromentletter}-${local.regioncode}"
  location            = local.location
  resource_group_name = local.resource_group_name

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }

    managed_rule_set {
      type    = "Microsoft_BotManagerRuleSet"
      version = "1.0"
    }
  }

  tags = var.defaulttags  
}

# Application Gateway v2 with WAF
resource "azurerm_application_gateway" "appgw" {
  name                = "demowaf-${local.enviromentletter}-${local.regioncode}"
  location            = local.location
  resource_group_name = local.resource_group_name
  firewall_policy_id = azurerm_web_application_firewall_policy.waf_policy.id
  tags = var.defaulttags

  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 2
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.appgw_identity.id]
  }

  ssl_certificate {
    name                = local.ssl-certificate-name
    key_vault_secret_id = data.azurerm_key_vault_secret.wildcard_cert.id
  }

  gateway_ip_configuration {
    name      = "appgw-ip-config"
    subnet_id = module.subnet_ApplicationGatewaySnet.subnet_id
  }

  frontend_port {
    name = "frontend-port-80"
    port = 80
  }

  frontend_port {
    name = "frontend-port-443"
    port = 443
  }

  frontend_ip_configuration {
    name                 = "frontend-public-ip"
    public_ip_address_id = azurerm_public_ip.appgw_pip.id
  }

  backend_address_pool {
    name  = "aks-backend-pool"
    fqdns = ["10.93.2.10"]
  }

  backend_address_pool {
    name  = "apim-backend-pool"
    fqdns = ["apim-agent-demo-eu.azure-api.net"]
  }

##ARC DEMO HTTP
  backend_http_settings {
    name                  = "beSetting-demoarc-waf-http"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 60
    pick_host_name_from_backend_address = false
    #probe_name = "probe-demoarc-waf-http"
  }

  http_listener {
    name                           = "listener-demoarc-waf-http"
    frontend_ip_configuration_name = "frontend-public-ip"
    frontend_port_name             = "frontend-port-80"
    protocol                       = "Http"
    host_name                      = local.hostname
  }

  request_routing_rule {
    name                       = "rule-demoarc-waf-http"
    rule_type                  = "Basic"
    http_listener_name         = "listener-demoarc-waf-http"
    backend_address_pool_name  = "aks-backend-pool"
    backend_http_settings_name = "beSetting-demoarc-waf-http"
    priority                   = 100
  }

  probe {
    name                = "probe-demoarc-waf-http"
    protocol            = "Http"
    host                = local.hostprobe
    path                = "/"
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3
    pick_host_name_from_backend_http_settings = false
  }

## ARC DEMO HTTPS
  backend_http_settings {
    name                                = "beSetting-demoarc-waf-https"
    cookie_based_affinity               = "Disabled"
    port                                = 443
    protocol                            = "Https"
    request_timeout                     = 60
    pick_host_name_from_backend_address = false
    #probe_name = "probe-demoarc-waf-https"
  }

  http_listener {
    name                           = "listener-demoarc-waf-https"
    frontend_ip_configuration_name = "frontend-public-ip"
    frontend_port_name             = "frontend-port-443"
    protocol                       = "Https"
    ssl_certificate_name           = local.ssl-certificate-name  
    host_name                      = local.hostname
  }

  request_routing_rule {
    name                       = "rule-demoarc-waf-https"
    rule_type                  = "Basic"
    http_listener_name         = "listener-demoarc-waf-https"
    backend_address_pool_name  = "aks-backend-pool"
    backend_http_settings_name = "beSetting-demoarc-waf-https"
    priority                   = 200
  }

  probe {
    name                = "probe-demoarc-waf-https"
    protocol            = "Https"
    host                = local.hostprobe
    path                = "/"
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3
    pick_host_name_from_backend_http_settings = false
  }


}

# Output Application Gateway Public IP
output "application_gateway_public_ip" {
  value       = azurerm_public_ip.appgw_pip.ip_address
  description = "Public IP address of Application Gateway"
}

output "application_gateway_fqdn" {
  value       = azurerm_public_ip.appgw_pip.fqdn
  description = "FQDN of Application Gateway"
}

