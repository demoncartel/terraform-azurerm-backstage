output "id" {
  description = "Resource ID of the registry."
  value       = azurerm_container_registry.this.id
}

output "login_server" {
  description = "Login server of the registry, e.g. crexample.azurecr.io."
  value       = azurerm_container_registry.this.login_server
}

output "private_endpoint_id" {
  description = "ID of the private endpoint, or null."
  value       = try(azurerm_private_endpoint.this[0].id, null)
}

output "public_network_access_enabled" {
  description = "Whether the public endpoint is enabled."
  value       = azurerm_container_registry.this.public_network_access_enabled
}
