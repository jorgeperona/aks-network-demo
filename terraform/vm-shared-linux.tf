resource "azurerm_network_interface" "vmsharedlinux-nic" {
    name  = "nic-vmsharedlinux-${local.enviromentletter}-${local.regioncode}"
    resource_group_name = "${local.resource_group_name}"          
    location            = "${local.location}" 

  ip_configuration {
    name                          = "internal"
    subnet_id                     = module.subnet_vnet_shared_infrastructure.subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address = "${var.ip-vm-sharedlinux[local.enviromentletter]}"
  }
}

resource "azurerm_linux_virtual_machine" "vmsharedlinux" {
    name  = "vmsharedlinux${local.enviromentletter}"
    resource_group_name = "${local.resource_group_name}"          
    location            = "${local.location}" 
    size                = "Standard_B2ts_v2"
    disable_password_authentication = false
    admin_username      = var.USERNAME
    admin_password      = var.VMPASSWORD
    network_interface_ids = [
        azurerm_network_interface.vmsharedlinux-nic.id,
    ]

    os_disk {
        caching              = "ReadWrite"
        storage_account_type = "Standard_LRS"
    }

    source_image_reference {
        publisher = "Canonical"
        offer     = "ubuntu-24_04-lts"
        sku       = "server"
        version   = "latest"
    }

}