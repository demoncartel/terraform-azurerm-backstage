output "environment_id" {
  description = "Resource ID of the Container Apps environment."
  value       = azurerm_container_app_environment.this.id
}

output "environment_default_domain" {
  description = "Default domain of the Container Apps environment."
  value       = azurerm_container_app_environment.this.default_domain
}

output "environment_static_ip_address" {
  description = "Static IP of the environment (private IP for internal environments)."
  value       = azurerm_container_app_environment.this.static_ip_address
}

output "app_id" {
  description = "Resource ID of the Container App."
  value       = azurerm_container_app.this.id
}

output "app_name" {
  description = "Name of the Container App."
  value       = azurerm_container_app.this.name
}

output "default_fqdn" {
  description = "Default FQDN of the app, derived from the environment."
  value       = local.default_fqdn
}

output "base_url" {
  description = "Base URL Backstage is served from."
  value       = local.base_url
}

output "custom_domain_verification_id" {
  description = "Value for the asuid.<hostname> TXT record that proves custom domain ownership."
  value       = azurerm_container_app.this.custom_domain_verification_id
  sensitive   = true
}

output "managed_certificate_id" {
  description = "ID of the managed certificate for the custom domain, or null."
  value       = try(azurerm_container_app_environment_managed_certificate.this[0].id, null)
}
