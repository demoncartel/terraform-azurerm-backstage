# Backstage runtime contract: env vars, secrets passthrough, probes, domains.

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
}

run "contract_env_vars_are_set" {
  command = apply

  assert {
    condition = alltrue([for k in [
      "POSTGRES_HOST", "POSTGRES_PORT", "POSTGRES_USER", "TECHDOCS_STORAGE_ACCOUNT",
      "TECHDOCS_CONTAINER", "AZURE_CLIENT_ID", "AUTH_MICROSOFT_CLIENT_ID", "AUTH_MICROSOFT_TENANT_ID",
    ] : contains(keys(local.app_env), k)])
    error_message = "Every plain runtime contract variable should be set."
  }

  assert {
    condition     = toset(keys(local.app_secret_env)) == toset(["AUTH_MICROSOFT_CLIENT_SECRET", "POSTGRES_PASSWORD"])
    error_message = "Only the Postgres password and Entra client secret should be Key Vault references by default."
  }

  assert {
    condition     = local.app_env["POSTGRES_HOST"] == "psql-mock.postgres.database.azure.com" && local.app_env["POSTGRES_PORT"] == "5432"
    error_message = "POSTGRES_HOST/PORT should come from the database module."
  }

  assert {
    condition     = local.app_env["AZURE_CLIENT_ID"] == output.managed_identity_client_id
    error_message = "AZURE_CLIENT_ID should be the managed identity client ID."
  }
}

run "app_env_and_secrets_pass_through" {
  command = plan

  variables {
    app_env = {
      LOG_LEVEL = "debug"
    }
    app_secrets = {
      GITHUB_TOKEN = "not-a-real-token"
    }
  }

  assert {
    condition     = local.app_env["LOG_LEVEL"] == "debug"
    error_message = "app_env should be passed to the container."
  }

  assert {
    condition     = contains(local.secret_names, "app-github-token")
    error_message = "app_secrets should be stored in Key Vault as app-<name>."
  }

  assert {
    condition     = contains(keys(local.app_secret_env), "GITHUB_TOKEN") && !contains(keys(local.app_env), "GITHUB_TOKEN")
    error_message = "app_secrets should only reach the container as Key Vault references."
  }
}

run "app_env_cannot_override_contract" {
  command = plan

  variables {
    app_env = {
      POSTGRES_HOST = "elsewhere"
    }
  }

  expect_failures = [var.app_env]
}

run "default_health_probe_paths" {
  command = plan

  assert {
    condition     = var.health_probes.liveness_path == "/.backstage/health/v1/liveness" && var.health_probes.readiness_path == "/.backstage/health/v1/readiness"
    error_message = "Probes should default to Backstage's root health endpoints."
  }

  assert {
    condition     = var.target_port == 7007
    error_message = "Default target port should be Backstage's 7007."
  }
}

run "custom_domain_sets_base_url" {
  command = apply

  variables {
    custom_domain = {
      hostname = "backstage.example.com"
    }
  }

  assert {
    condition     = output.backstage_url == "https://backstage.example.com"
    error_message = "backstage_url should use the custom domain."
  }

  assert {
    condition     = output.entra_redirect_uri == "https://backstage.example.com/api/auth/microsoft/handler/frame"
    error_message = "The redirect URI should use the custom domain."
  }

  assert {
    condition     = module.compute.managed_certificate_id != null
    error_message = "A managed certificate should be requested when no certificate_id is given."
  }
}
