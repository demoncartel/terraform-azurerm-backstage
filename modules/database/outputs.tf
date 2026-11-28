output "id" {
  description = "Resource ID of the server."
  value       = azurerm_postgresql_flexible_server.this.id
}

output "fqdn" {
  description = "FQDN of the server."
  value       = azurerm_postgresql_flexible_server.this.fqdn
}

output "administrator_login" {
  description = "Administrator login name."
  value       = azurerm_postgresql_flexible_server.this.administrator_login
}

output "administrator_password" {
  description = "Generated administrator password."
  value       = random_password.admin.result
  sensitive   = true
}

output "database_name" {
  description = "Name of the Backstage database."
  value       = azurerm_postgresql_flexible_server_database.backstage.name
}

output "public_network_access_enabled" {
  description = "Whether the public endpoint is enabled."
  value       = azurerm_postgresql_flexible_server.this.public_network_access_enabled
}
