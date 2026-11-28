output "backstage_url" {
  description = "URL of the deployed app."
  value       = module.backstage.backstage_url
}

output "resource_group_name" {
  description = "Resource group containing the deployment."
  value       = module.backstage.resource_group_name
}
