locals {
  network_plugin_aks = "azure"
  network_plugin_mode_aks = "overlay"
  network_policy_aks = "cilium"
  network_data_plane_aks = "cilium"
  dns_service_ip_aks = "172.20.0.10"
  service_cidr_aks = "172.20.0.0/16"
  load_balancer_sku_aks = "standard"
  outbound_type_aks = "userDefinedRouting"
  kubernetes_version_aks = "1.33.6"
  nodepool_name_aks = "systempool"
  node_count_aks = 1
  vm_size_aks = "Standard_D4as_v6"
  os_disk_size_gb_aks = 128
  nodepool_type_aks = "VirtualMachineScaleSets"
  auto_scaling_enabled_aks = true
  vnet_subnet_id_aks = module.subnet_vnet_aks_snetaks_overlay.subnet_id  # Subnet de la VNet para los nodos
  pod_cidr_aks       = "192.168.0.0/16"                                  # Red overlay virtual para los pods (no existe en la VNet)
  os_disk_type_aks = "Managed"
  max_count_aks = 2
  min_count_aks = 1
  cluster_name_aks = "akslab-overlay-demo-sc"
}

resource "azurerm_kubernetes_cluster" "akslabcluster-overlay" {
  name                = local.cluster_name_aks
  location            = local.location
  resource_group_name = local.resource_group_name
  private_cluster_enabled = false
  local_account_disabled  = true
  sku_tier = "Free"
  image_cleaner_enabled = false
  kubernetes_version = local.kubernetes_version_aks
  workload_identity_enabled = true
  dns_prefix = "${local.cluster_name_aks}-dns"
  oidc_issuer_enabled = true

  azure_active_directory_role_based_access_control {
    admin_group_object_ids = var.ADMIN_GROUP_OBJECT_IDS_AKS
    azure_rbac_enabled = true
  }

  identity {
    type = "SystemAssigned"
  }

  default_node_pool {
    name                 = local.nodepool_name_aks
    node_count           = local.node_count_aks
    vm_size              = local.vm_size_aks
    os_disk_size_gb      = local.os_disk_size_gb_aks
    type                 = local.nodepool_type_aks
    auto_scaling_enabled = local.auto_scaling_enabled_aks
    orchestrator_version = local.kubernetes_version_aks
    vnet_subnet_id       = local.vnet_subnet_id_aks  # Subnet de la VNet para los nodos
    os_disk_type         = local.os_disk_type_aks
    max_count            = local.max_count_aks
    min_count            = local.min_count_aks
    tags = {  }

    upgrade_settings {
      # Si quieres los valores por defecto, puedes omitir los atributos o ponerlos a null
      drain_timeout_in_minutes      = 0
      max_surge                    = "10%"
      node_soak_duration_in_minutes = 0
    }
  }

  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }
    
  network_profile {
    network_plugin        = local.network_plugin_aks
    network_plugin_mode   = local.network_plugin_mode_aks
    network_policy        = local.network_policy_aks
    network_data_plane    = local.network_data_plane_aks
    dns_service_ip        = local.dns_service_ip_aks    
    service_cidr          = local.service_cidr_aks
    pod_cidr              = local.pod_cidr_aks           # Red overlay virtual para los pods
    load_balancer_sku     = local.load_balancer_sku_aks
    outbound_type         = local.outbound_type_aks
  }


  tags = var.defaulttags

   depends_on = [
      azurerm_subnet_route_table_association.udr-aks-association-overlay,
      azurerm_container_registry.ksdemolab-acr
  ]

}

# RBAC Role Assignment - Network Contributor - AKS Overlay
resource "azurerm_role_assignment" "aks_overlay_network_contributor" {
  scope                = azurerm_virtual_network.vnet-aks-overlay.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-overlay.identity[0].principal_id
}

# RBAC Role Assignment - Key Vault Secrets User - AKS Overlay
resource "azurerm_role_assignment" "aks_overlay_kv_secrets" {
  scope                = azurerm_key_vault.centralkeyvault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-overlay.kubelet_identity[0].object_id
}

# RBAC Role Assignment - Key Vault Certificate User - AKS Overlay
resource "azurerm_role_assignment" "aks_overlay_kv_certificates" {
  scope                = azurerm_key_vault.centralkeyvault.id
  role_definition_name = "Key Vault Certificate User"
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-overlay.kubelet_identity[0].object_id
}

# RBAC Role Assignment - ACR Pull- AKS Overlay
resource "azurerm_role_assignment" "aks_acr_pull_overlay" {
  scope                = azurerm_container_registry.ksdemolab-acr.id  
  role_definition_name = "AcrPull"  
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-overlay.kubelet_identity[0].object_id
}
