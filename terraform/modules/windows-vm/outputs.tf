# Outputs of the windows-vm module (available as module.vm["001"].id etc.).
output "id" { value = azurerm_windows_virtual_machine.this.id }
output "private_ip" { value = azurerm_network_interface.this.private_ip_address }
