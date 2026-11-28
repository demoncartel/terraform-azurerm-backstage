output "id" {
  description = "Resource ID of the managed identity."
  value       = azurerm_user_assigned_identity.this.id
}

output "client_id" {
  description = "Client ID of the managed identity."
  value       = azurerm_user_assigned_identity.this.client_id
}

output "principal_id" {
  description = "Principal (object) ID of the managed identity."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "role_assignments_ready" {
  description = "Opaque value that becomes known once role assignments have propagated. Depend on it before using the identity."
  value       = time_sleep.rbac_propagation.id
}
