output "backstage_url" {
  description = "URL of the app; resolves only inside the VNet."
  value       = module.backstage.backstage_url
}

output "virtual_network_id" {
  description = "VNet to peer with, or to place a jump box in."
  value       = module.backstage.virtual_network_id
}
