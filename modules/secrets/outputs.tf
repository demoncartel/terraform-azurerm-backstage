output "id" {
  description = "Resource ID of the Key Vault."
  value       = azurerm_key_vault.this.id
}

output "vault_uri" {
  description = "URI of the Key Vault."
  value       = azurerm_key_vault.this.vault_uri
}

output "secret_versionless_ids" {
  description = "Versionless secret IDs keyed by secret name, for Container Apps Key Vault references (always resolve the latest version)."
  value       = { for k, s in azurerm_key_vault_secret.this : k => s.versionless_id }
}
