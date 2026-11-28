output "backstage_url" {
  description = "Base URL Backstage is served from."
  value       = module.compute.base_url
}

output "container_app_name" {
  description = "Name of the Backstage Container App."
  value       = module.compute.app_name
}

output "container_app_environment_id" {
  description = "Resource ID of the Container Apps environment."
  value       = module.compute.environment_id
}

output "resource_group_name" {
  description = "Resource group containing the platform."
  value       = local.resource_group_name
}

output "managed_identity_client_id" {
  description = "Client ID of the Backstage user-assigned managed identity (set as AZURE_CLIENT_ID in the app)."
  value       = module.identity.client_id
}

output "managed_identity_principal_id" {
  description = "Principal ID of the Backstage managed identity, for granting further roles."
  value       = module.identity.principal_id
}

output "acr_login_server" {
  description = "Login server of the container registry to push the Backstage image to."
  value       = module.registry.login_server
}

output "key_vault_uri" {
  description = "URI of the Key Vault holding Backstage secrets."
  value       = module.secrets.vault_uri
}

output "techdocs_storage_account" {
  description = "Name of the TechDocs storage account."
  value       = module.storage.account_name
}

output "techdocs_container" {
  description = "Name of the TechDocs blob container."
  value       = module.storage.container_name
}

output "postgres_fqdn" {
  description = "FQDN of the PostgreSQL Flexible Server."
  value       = module.database.fqdn
}

output "entra_client_id" {
  description = "Client ID of the Backstage Entra app registration, or null when SSO is disabled."
  value       = try(module.entra[0].client_id, null)
}

output "entra_tenant_id" {
  description = "Tenant ID of the Backstage Entra app registration, or null when SSO is disabled."
  value       = try(module.entra[0].tenant_id, null)
}

output "entra_redirect_uri" {
  description = "Redirect URI registered for the Backstage Microsoft auth provider, or null when SSO is disabled."
  value       = var.enable_entra_sso ? "${module.compute.base_url}/api/auth/microsoft/handler/frame" : null
}

output "custom_domain_verification_id" {
  description = "Value for the `asuid.<hostname>` TXT record required before binding custom_domain."
  value       = module.compute.custom_domain_verification_id
  sensitive   = true
}

output "container_app_default_fqdn" {
  description = "Default FQDN of the Container App; point a custom domain CNAME here."
  value       = module.compute.default_fqdn
}

output "virtual_network_id" {
  description = "Resource ID of the VNet (private mode), or null."
  value       = try(module.network[0].vnet_id, null)
}

output "private_endpoints_subnet_id" {
  description = "Private-endpoint subnet (private mode), or null. Useful for jump boxes or extra endpoints."
  value       = try(module.network[0].private_endpoints_subnet_id, null)
}
