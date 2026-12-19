output "lb_public_ip" {
  value = azurerm_public_ip.lb.ip_address
}

output "admin_password" {
  value     = random_password.vm.result
  sensitive = true
}
