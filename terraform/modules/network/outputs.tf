# Outputs of the network module: what other modules can consume (e.g. module.network.subnet_id).
output "subnet_id" { value = azurerm_subnet.this.id }
output "vnet_id" { value = azurerm_virtual_network.this.id }
output "nsg_id" { value = azurerm_network_security_group.this.id }
