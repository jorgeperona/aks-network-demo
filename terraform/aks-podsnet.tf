locals {
  network_plugin_aks_podsubnet = "azure"
  network_policy_aks_podsubnet = "cilium"
  network_data_plane_aks_podsubnet = "cilium"
  dns_service_ip_aks_podsubnet = "172.16.0.10"
  service_cidr_aks_podsubnet = "172.16.0.0/16"
  load_balancer_sku_aks_podsubnet = "standard"
  outbound_type_aks_podsubnet = "userDefinedRouting"
  kubernetes_version_aks_podsubnet = "1.33.6"
  nodepool_name_aks_podsubnet = "systempool"
  node_count_aks_podsubnet = 1
  vm_size_aks_podsubnet = "Standard_D4as_v6"
  os_disk_size_gb_aks_podsubnet = 128
  nodepool_type_aks_podsubnet = "VirtualMachineScaleSets"
  auto_scaling_enabled_aks_podsubnet = true
  vnet_subnet_id_aks_podsubnet = module.subnet_vnet_aks_snetaks_podsubnet.subnet_id  # Subnet compartida para nodos y pods
  os_disk_type_aks_podsubnet = "Managed"
  max_count_aks_podsubnet = 2
  min_count_aks_podsubnet = 1
  cluster_name_aks_podsubnet = "akslab-podsubnet-demo-sc"
}

resource "azurerm_kubernetes_cluster" "akslabcluster-podsubnet" {
  name                = local.cluster_name_aks_podsubnet
  location            = local.location
  resource_group_name = local.resource_group_name
  private_cluster_enabled = false
  local_account_disabled  = true
  sku_tier = "Free"
  image_cleaner_enabled = false
  kubernetes_version = local.kubernetes_version_aks_podsubnet
  workload_identity_enabled = true
  dns_prefix = "${local.cluster_name_aks_podsubnet}-dns"
  oidc_issuer_enabled = true

  azure_active_directory_role_based_access_control {
    admin_group_object_ids = var.ADMIN_GROUP_OBJECT_IDS_AKS
    azure_rbac_enabled = true
  }

  identity {
    type = "SystemAssigned"
  }

  default_node_pool {
    name                 = local.nodepool_name_aks_podsubnet
    node_count           = local.node_count_aks_podsubnet
    vm_size              = local.vm_size_aks_podsubnet
    os_disk_size_gb      = local.os_disk_size_gb_aks_podsubnet
    type                 = local.nodepool_type_aks_podsubnet
    auto_scaling_enabled = local.auto_scaling_enabled_aks_podsubnet
    orchestrator_version = local.kubernetes_version_aks_podsubnet
    vnet_subnet_id       = local.vnet_subnet_id_aks_podsubnet  # Subnet compartida para nodos y pods
    os_disk_type         = local.os_disk_type_aks_podsubnet
    max_count            = local.max_count_aks_podsubnet
    min_count            = local.min_count_aks_podsubnet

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

  service_mesh_profile {
    external_ingress_gateway_enabled = false
    internal_ingress_gateway_enabled = false
    mode                             = "Istio"
    revisions                        = [
        "asm-1-27",
      ]
  }

  network_profile {
    network_plugin      = local.network_plugin_aks_podsubnet  # "azure"
    network_policy      = local.network_policy_aks_podsubnet  # "cilium"
    network_data_plane  = local.network_data_plane_aks_podsubnet  # "cilium"
    dns_service_ip      = local.dns_service_ip_aks_podsubnet
    service_cidr        = local.service_cidr_aks_podsubnet
    # Sin pod_cidr: las IPs de pods vienen de la VNet subnet (pod_subnet_id)
    load_balancer_sku   = local.load_balancer_sku_aks_podsubnet
    outbound_type       = local.outbound_type_aks_podsubnet
  }

  depends_on = [
      azurerm_subnet_route_table_association.udr-aks-association-podsubnet,
      azurerm_container_registry.ksdemolab-acr
  ]
}

# RBAC Role Assignment - Network Contributor - AKS Pod Subnet
resource "azurerm_role_assignment" "aks_podsubnet_network_contributor" {
  scope                = azurerm_virtual_network.vnet-aks-podsubnet.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-podsubnet.identity[0].principal_id
}

# RBAC Role Assignment - Key Vault Secrets User - AKS Pod Subnet
resource "azurerm_role_assignment" "aks_podsubnet_kv_secrets" {
  scope                = azurerm_key_vault.centralkeyvault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-podsubnet.kubelet_identity[0].object_id
                         
}

# RBAC Role Assignment - Key Vault Certificate User - AKS Pod Subnet
resource "azurerm_role_assignment" "aks_podsubnet_kv_certificates" {
  scope                = azurerm_key_vault.centralkeyvault.id
  role_definition_name = "Key Vault Certificate User"
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-podsubnet.kubelet_identity[0].object_id
}

# RBAC Role Assignment - ACR - AKS Pod Subnet
resource "azurerm_role_assignment" "aks_acr_pull_podsubnet" {
  scope                = azurerm_container_registry.ksdemolab-acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.akslabcluster-podsubnet.kubelet_identity[0].object_id
}




