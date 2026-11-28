output "vnet_id" {
  description = "Resource ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the virtual network."
  value       = azurerm_virtual_network.this.name
}

output "aca_subnet_id" {
  description = "Subnet delegated to Container Apps."
  value       = azurerm_subnet.aca.id
}

output "postgres_subnet_id" {
  description = "Subnet delegated to PostgreSQL Flexible Server."
  value       = azurerm_subnet.postgres.id
}

output "private_endpoints_subnet_id" {
  description = "Subnet for private endpoints."
  value       = azurerm_subnet.private_endpoints.id
}

output "private_dns_zone_ids" {
  description = "Private DNS zone IDs keyed by key_vault, blob, acr and postgres. Known only once the zones are linked to the VNet."
  value       = { for k, z in azurerm_private_dns_zone.this : k => z.id }

  # Consumers (Postgres in particular) need the VNet link in place first.
  depends_on = [azurerm_private_dns_zone_virtual_network_link.this]
}

output "subnet_prefixes" {
  description = "Address prefixes of the module's subnets."
  value       = local.subnets
}

output "network_security_group_ids" {
  description = "NSG IDs keyed by subnet (aca, psql, pe)."
  value       = { for k, n in azurerm_network_security_group.this : k => n.id }
}
