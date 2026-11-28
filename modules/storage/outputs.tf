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
