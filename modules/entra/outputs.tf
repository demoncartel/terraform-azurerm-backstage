output "client_id" {
  description = "Application (client) ID."
  value       = azuread_application.this.client_id
}

output "tenant_id" {
  description = "Tenant ID of the app registration."
  value       = data.azuread_client_config.current.tenant_id
}

output "application_object_id" {
  description = "Object ID of the app registration."
  value       = azuread_application.this.object_id
}

output "service_principal_object_id" {
  description = "Object ID of the service principal."
  value       = azuread_service_principal.this.object_id
}

output "client_secret" {
  description = "Current client secret."
  value       = azuread_application_password.this.value
  sensitive   = true
}
