output "public_ip" { value = azurerm_public_ip.this.ip_address }
output "backend_pool_id" { value = azurerm_lb_backend_address_pool.this.id }
# Expõe a outbound rule para ordenar dependências no chamador
output "outbound_rule_id" { value = azurerm_lb_outbound_rule.this.id }
