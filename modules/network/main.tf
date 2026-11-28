locals {
  # Carve fixed-size subnets out of the first /22 of the address space:
  #   x.x.0.0/23  Container Apps infrastructure (workload profiles need >= /27;
  #               a /23 leaves room for scale-out and dedicated profiles)
  #   x.x.2.0/24  PostgreSQL Flexible Server (delegated)
  #   x.x.3.0/24  private endpoints
  space       = var.address_space[0]
  prefix_bits = tonumber(split("/", local.space)[1])

  subnets = {
    aca      = cidrsubnet(local.space, 23 - local.prefix_bits, 0)
    postgres = cidrsubnet(local.space, 24 - local.prefix_bits, 2)
    pe       = cidrsubnet(local.space, 24 - local.prefix_bits, 3)
  }

  private_dns_zones = {
    key_vault = "privatelink.vaultcore.azure.net"
    blob      = "privatelink.blob.core.windows.net"
    acr       = "privatelink.azurecr.io"
    postgres  = var.postgres_private_dns_zone_name
  }
}

resource "azurerm_virtual_network" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags
}

resource "azurerm_subnet" "aca" {
  name                            = "snet-aca"
  resource_group_name             = var.resource_group_name
  virtual_network_name            = azurerm_virtual_network.this.name
  address_prefixes                = [local.subnets.aca]
  default_outbound_access_enabled = true

  delegation {
    name = "aca"

    service_delegation {
      name    = "Microsoft.App/environments"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "postgres" {
  name                 = "snet-psql"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [local.subnets.postgres]

  delegation {
    name = "postgres"

    service_delegation {
      name    = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "private_endpoints" {
  name                              = "snet-pe"
  resource_group_name               = var.resource_group_name
  virtual_network_name              = azurerm_virtual_network.this.name
  address_prefixes                  = [local.subnets.pe]
  private_endpoint_network_policies = "Disabled"
}

resource "azurerm_private_dns_zone" "this" {
  for_each = local.private_dns_zones

  name                = each.value
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = local.private_dns_zones

  name                  = "link-${each.key}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this[each.key].name
  virtual_network_id    = azurerm_virtual_network.this.id
  registration_enabled  = false
  tags                  = var.tags
}

# One NSG per subnet. The default rules (allow VNet and Azure Load Balancer
# inbound, deny other inbound, allow outbound) are what Container Apps,
# VNet-integrated Postgres and private endpoints need; add rules here if a
# client's policy requires explicit ones.
resource "azurerm_network_security_group" "this" {
  for_each = toset(["aca", "psql", "pe"])

  name                = "nsg-${var.name}-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = {
    aca  = azurerm_subnet.aca.id
    psql = azurerm_subnet.postgres.id
    pe   = azurerm_subnet.private_endpoints.id
  }

  subnet_id                 = each.value
  network_security_group_id = azurerm_network_security_group.this[each.key].id
}
