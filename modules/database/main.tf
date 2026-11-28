resource "random_password" "admin" {
  length           = 32
  special          = true
  override_special = "-_.~"
  min_lower        = 2
  min_upper        = 2
  min_numeric      = 2
  min_special      = 2
}

resource "azurerm_postgresql_flexible_server" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  version             = var.postgres_version
  sku_name            = var.sku_name
  storage_mb          = var.storage_mb
  auto_grow_enabled   = true

  administrator_login    = var.administrator_login
  administrator_password = random_password.admin.result

  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = false

  public_network_access_enabled = var.vnet_integration_enabled ? false : var.public_network_access_enabled
  delegated_subnet_id           = var.vnet_integration_enabled ? var.delegated_subnet_id : null
  private_dns_zone_id           = var.vnet_integration_enabled ? var.private_dns_zone_id : null

  dynamic "high_availability" {
    for_each = var.high_availability_enabled ? [1] : []

    content {
      mode = "ZoneRedundant"
    }
  }

  authentication {
    password_auth_enabled         = true
    active_directory_auth_enabled = false
  }

  tags = var.tags

  lifecycle {
    # Azure picks the zones at creation and may swap primary/standby on failover.
    ignore_changes = [zone, high_availability[0].standby_availability_zone]
  }
}

resource "azurerm_postgresql_flexible_server_database" "backstage" {
  name      = var.database_name
  server_id = azurerm_postgresql_flexible_server.this.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}

# Public mode only: Container Apps on the Consumption plan has no fixed egress
# IP, so allow traffic from Azure services. Access is still password + TLS.
resource "azurerm_postgresql_flexible_server_firewall_rule" "azure_services" {
  count = !var.vnet_integration_enabled && var.public_network_access_enabled && var.allow_azure_services ? 1 : 0

  name             = "AllowAllAzureServicesAndResourcesWithinAzureIps"
  server_id        = azurerm_postgresql_flexible_server.this.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}
