output "account_id" {
  description = "Resource ID of the storage account."
  value       = azurerm_storage_account.this.id
}

output "account_name" {
  description = "Name of the storage account."
  value       = azurerm_storage_account.this.name
}

output "container_id" {
  description = "Resource Manager ID of the TechDocs container (usable as a role assignment scope)."
  value       = azurerm_storage_container.techdocs.id
}

output "container_name" {
  description = "Name of the TechDocs container."
  value       = azurerm_storage_container.techdocs.name
}

output "private_endpoint_id" {
  description = "ID of the private endpoint, or null."
  value       = try(azurerm_private_endpoint.this[0].id, null)
}

output "public_network_access_enabled" {
  description = "Whether the public endpoint is enabled."
  value       = azurerm_storage_account.this.public_network_access_enabled
}
