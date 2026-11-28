output "profile_id" {
  description = "Resource ID of the Front Door profile."
  value       = azurerm_cdn_frontdoor_profile.this.id
}

output "endpoint_host_name" {
  description = "Default *.azurefd.net hostname of the endpoint."
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
}

output "base_url" {
  description = "Public base URL served by Front Door."
  value       = local.base_url
}

output "custom_domain_validation_token" {
  description = "Value for the _dnsauth.<hostname> TXT record, or null."
  value       = try(azurerm_cdn_frontdoor_custom_domain.this[0].validation_token, null)
}

output "waf_policy_id" {
  description = "Resource ID of the WAF policy."
  value       = azurerm_cdn_frontdoor_firewall_policy.this.id
}
