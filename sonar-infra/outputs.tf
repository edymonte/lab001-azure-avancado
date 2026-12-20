output "sonar_url" {
  description = "Use como variable SONAR_HOST_URL no GitHub"
  value       = "https://${azurerm_container_app.sonar.ingress[0].fqdn}"
}
