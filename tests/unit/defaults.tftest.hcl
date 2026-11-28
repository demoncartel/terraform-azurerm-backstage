# Unit tests: no Azure access. azurerm/azuread/time are mocked; random is real.

mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "00000000-0000-0000-0000-000000000001"
      object_id       = "00000000-0000-0000-0000-000000000002"
      client_id       = "00000000-0000-0000-0000-000000000004"
      subscription_id = "00000000-0000-0000-0000-000000000003"
    }
  }

  mock_data "azurerm_resource_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-existing"
    }
  }

  mock_resource "azurerm_resource_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock"
    }
  }

  mock_resource "azurerm_log_analytics_workspace" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.OperationalInsights/workspaces/log-mock"
      workspace_id = "00000000-0000-0000-0000-000000000010"
    }
  }

  mock_resource "azurerm_application_insights" {
    defaults = {
      id                = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Insights/components/appi-mock"
      connection_string = "InstrumentationKey=00000000-0000-0000-0000-000000000011"
    }
  }

  mock_resource "azurerm_container_registry" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.ContainerRegistry/registries/crmock"
      login_server = "crmock.azurecr.io"
    }
  }

  mock_resource "azurerm_key_vault" {
    defaults = {
      id        = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-mock"
      vault_uri = "https://kv-mock.vault.azure.net/"
    }
  }

  mock_resource "azurerm_key_vault_secret" {
    defaults = {
      id             = "https://kv-mock.vault.azure.net/secrets/mock/00000000000000000000000000000000"
      versionless_id = "https://kv-mock.vault.azure.net/secrets/mock"
    }
  }

  mock_resource "azurerm_postgresql_flexible_server" {
    defaults = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.DBforPostgreSQL/flexibleServers/psql-mock"
      fqdn = "psql-mock.postgres.database.azure.com"
    }
  }

  mock_resource "azurerm_storage_account" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/stmock"
    }
  }

  mock_resource "azurerm_storage_container" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/stmock/blobServices/default/containers/techdocs"
    }
  }

  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-mock"
      client_id    = "00000000-0000-0000-0000-000000000020"
      principal_id = "00000000-0000-0000-0000-000000000021"
    }
  }

  mock_resource "azurerm_container_app_environment" {
    defaults = {
      id                = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.App/managedEnvironments/cae-mock"
      default_domain    = "happy-rock-123.uksouth.azurecontainerapps.io"
      static_ip_address = "10.60.0.100"
    }
  }

  mock_resource "azurerm_container_app" {
    defaults = {
      id                   = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.App/containerApps/ca-mock"
      latest_revision_fqdn = "ca-mock--rev1.happy-rock-123.uksouth.azurecontainerapps.io"
    }
  }

  mock_resource "azurerm_virtual_network" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Network/virtualNetworks/vnet-mock"
    }
  }

  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Network/virtualNetworks/vnet-mock/subnets/snet-mock"
    }
  }

  mock_resource "azurerm_private_dns_zone" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Network/privateDnsZones/privatelink.mock.net"
    }
  }

  mock_resource "azurerm_private_endpoint" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Network/privateEndpoints/pe-mock"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_profile" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_endpoint" {
    defaults = {
      id        = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/afdEndpoints/fde-mock"
      host_name = "fde-mock-abc123.z01.azurefd.net"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_origin_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/originGroups/og-mock"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_origin" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/originGroups/og-mock/origins/o-mock"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_route" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/afdEndpoints/fde-mock/routes/r-mock"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_custom_domain" {
    defaults = {
      id               = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/customDomains/cd-mock"
      validation_token = "mock-token"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_firewall_policy" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Network/frontDoorWebApplicationFirewallPolicies/wafmock"
    }
  }
  mock_resource "azurerm_container_app_environment_managed_certificate" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.App/managedEnvironments/cae-mock/managedCertificates/mc-mock"
    }
  }

  mock_resource "azurerm_private_dns_zone_virtual_network_link" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Network/privateDnsZones/privatelink.mock.net/virtualNetworkLinks/link-mock"
    }
  }
  mock_resource "azurerm_network_security_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Network/networkSecurityGroups/nsg-mock"
    }
  }
  mock_resource "azurerm_cdn_frontdoor_security_policy" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/securityPolicies/sp-mock"
    }
  }

  mock_resource "azurerm_cdn_frontdoor_custom_domain_association" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/associations/assoc-mock"
    }
  }
}

mock_provider "azuread" {
  mock_data "azuread_client_config" {
    defaults = {
      tenant_id = "00000000-0000-0000-0000-000000000001"
      object_id = "00000000-0000-0000-0000-000000000002"
    }
  }

  mock_data "azuread_application_published_app_ids" {
    defaults = {
      result = {
        MicrosoftGraph = "00000003-0000-0000-c000-000000000000"
      }
    }
  }

  mock_data "azuread_service_principal" {
    defaults = {
      object_id = "00000000-0000-0000-0000-0000000000aa"
      oauth2_permission_scope_ids = {
        openid         = "37f7f235-527c-4136-accd-4a02d197296e"
        profile        = "14dad69e-099b-42c9-810b-d002981feec1"
        email          = "64a6cdd6-aab1-4aaf-94b8-3cc8405e90d0"
        offline_access = "7427e0e9-2fba-42fe-b0c0-848c9e6a8182"
        "User.Read"    = "e1fe6dd8-ba31-4d61-89e7-88639da4683d"
      }
      app_role_ids = {
        "User.Read.All"        = "df021288-bdef-4463-88db-98f22de89214"
        "GroupMember.Read.All" = "98830695-27a2-44f7-8c18-0c3ebc9698f6"
      }
    }
  }

  mock_resource "azuread_application" {
    defaults = {
      id        = "/applications/00000000-0000-0000-0000-0000000000b1"
      object_id = "00000000-0000-0000-0000-0000000000b1"
      client_id = "00000000-0000-0000-0000-0000000000b2"
    }
  }

  mock_resource "azuread_service_principal" {
    defaults = {
      object_id = "00000000-0000-0000-0000-0000000000b3"
    }
  }
}

mock_provider "time" {
  mock_resource "time_rotating" {
    defaults = {
      id               = "2026-01-01T00:00:00Z"
      rfc3339          = "2026-01-01T00:00:00Z"
      rotation_rfc3339 = "2026-06-30T00:00:00Z"
    }
  }
}

variables {
  name_prefix = "bstg"
  environment = "dev"
}

run "naming_follows_caf" {
  command = apply

  assert {
    condition     = azurerm_resource_group.this[0].name == "rg-bstg-dev"
    error_message = "Resource group name should be rg-<prefix>-<env>."
  }

  assert {
    condition     = output.container_app_name == "ca-bstg-dev"
    error_message = "Container App name should be ca-<prefix>-<env>."
  }

  assert {
    condition     = can(regex("^kv-bstgdev-[a-z0-9]{6}$", local.names.key_vault)) && length(local.names.key_vault) <= 24
    error_message = "Key Vault name should be kv-<compact>-<suffix> and at most 24 characters."
  }

  assert {
    condition     = can(regex("^stbstgdev[a-z0-9]{6}$", local.names.storage_account)) && length(local.names.storage_account) <= 24
    error_message = "Storage account name should be st<compact><suffix>, lowercase alphanumeric, at most 24 characters."
  }

  assert {
    condition     = can(regex("^crbstgdev[a-z0-9]{6}$", local.names.container_registry))
    error_message = "Registry name should be cr<compact><suffix>."
  }

  assert {
    condition     = can(regex("^psql-bstg-dev-[a-z0-9]{6}$", local.names.postgres))
    error_message = "Postgres name should be psql-<prefix>-<env>-<suffix>."
  }

  assert {
    condition     = output.backstage_url == "https://ca-bstg-dev.happy-rock-123.uksouth.azurecontainerapps.io"
    error_message = "backstage_url should be derived from the app name and the environment default domain."
  }
}

run "names_fit_limits_at_max_input_length" {
  command = plan

  variables {
    name_prefix = "abcdefghij"
    environment = "abcdefgh"
  }

  assert {
    condition     = length(local.names.container_app) <= 32
    error_message = "Container App names are limited to 32 characters."
  }

  assert {
    condition     = length("kv-${substr(local.compact, 0, 14)}-xxxxxx") <= 24
    error_message = "Key Vault names are limited to 24 characters."
  }

  assert {
    condition     = length("st${substr(local.compact, 0, 16)}xxxxxx") <= 24
    error_message = "Storage account names are limited to 24 characters."
  }
}

run "tags_are_merged_with_module_defaults" {
  command = plan

  variables {
    tags = {
      owner      = "platform-team"
      managed-by = "someone-else"
    }
  }

  assert {
    condition     = azurerm_resource_group.this[0].tags["owner"] == "platform-team"
    error_message = "Caller tags should be applied."
  }

  assert {
    condition     = azurerm_resource_group.this[0].tags["managed-by"] == "terraform" && azurerm_resource_group.this[0].tags["module"] == "terraform-azurerm-backstage"
    error_message = "Module default tags should always be present and win over caller tags."
  }
}

run "existing_resource_group_is_used" {
  command = plan

  variables {
    resource_group_name = "rg-existing"
  }

  assert {
    condition     = length(azurerm_resource_group.this) == 0
    error_message = "No resource group should be created when resource_group_name is set."
  }
}

run "invalid_name_prefix_is_rejected" {
  command = plan

  variables {
    name_prefix = "Bad_Prefix"
  }

  expect_failures = [var.name_prefix]
}
