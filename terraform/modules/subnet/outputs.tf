output "subnet_id" {
  description = "The ID of the subnet."
  value       = azurerm_subnet.this.id
}

output "nsg_name" {
  description = "The name of the Network Security Group."
  value       = var.enable_nsg ? azurerm_network_security_group.this[0].name : null
}


