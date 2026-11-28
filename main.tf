# Root module: wires the submodules together based on the input switches.

data "azurerm_client_config" "current" {}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
  numeric = true
}

resource "azurerm_resource_group" "this" {
  count = var.resource_group_name == null ? 1 : 0

  name     = local.names.resource_group
  location = var.location
  tags     = local.tags
}

data "azurerm_resource_group" "existing" {
  count = var.resource_group_name == null ? 0 : 1

  name = var.resource_group_name
}

module "network" {
  source = "./modules/network"
  count  = local.private ? 1 : 0

  name                           = local.names.virtual_network
  location                       = var.location
  resource_group_name            = local.resource_group_name
  address_space                  = var.vnet_address_space
  postgres_private_dns_zone_name = "${local.base}.private.postgres.database.azure.com"
  tags                           = local.tags
}

locals {
  network = local.private ? module.network[0] : null

  private_endpoint = {
    for k in ["key_vault", "blob", "acr"] : k => local.private ? {
      subnet_id           = local.network.private_endpoints_subnet_id
      private_dns_zone_id = local.network.private_dns_zone_ids[k]
    } : null
  }
}

module "observability" {
  source = "./modules/observability"

  log_analytics_name          = local.names.log_analytics
  application_insights_name   = local.names.application_insights
  location                    = var.location
  resource_group_name         = local.resource_group_name
  enable_application_insights = var.enable_application_insights
  tags                        = local.tags
}

module "registry" {
  source = "./modules/registry"

  name                = local.names.container_registry
  location            = var.location
  resource_group_name = local.resource_group_name
  sku                 = local.acr_sku

  public_network_access_enabled = !local.private
  private_endpoint              = local.private_endpoint.acr

  tags = local.tags
}

module "database" {
  source = "./modules/database"

  name                = local.names.postgres
  location            = var.location
  resource_group_name = local.resource_group_name
  sku_name            = local.sku.postgres_sku
  storage_mb          = local.sku.postgres_storage_mb

  high_availability_enabled = var.postgres_high_availability
  backup_retention_days     = var.postgres_backup_retention_days

  vnet_integration_enabled = local.private
  delegated_subnet_id      = local.private ? local.network.postgres_subnet_id : null
  private_dns_zone_id      = local.private ? local.network.private_dns_zone_ids["postgres"] : null

  tags = local.tags
}

module "storage" {
  source = "./modules/storage"

  name                = local.names.storage_account
  location            = var.location
  resource_group_name = local.resource_group_name
  replication_type    = local.sku.storage_replication

  public_network_access_enabled = !local.private
  private_endpoint              = local.private_endpoint.blob

  tags = local.tags
}

module "entra" {
  source = "./modules/entra"
  count  = var.enable_entra_sso ? 1 : 0

  display_name             = "backstage-${local.base}"
  base_url                 = module.compute.base_url
  redirect_uri             = "${module.compute.base_url}/api/auth/microsoft/handler/frame"
  enable_msgraph_ingestion = var.enable_msgraph_ingestion
  grant_admin_consent      = var.entra_grant_admin_consent
}

locals {
  # app_secrets keys are not secret; only the values are.
  app_secret_keys = nonsensitive(toset(keys(var.app_secrets)))
  app_secret_kv_names = {
    for k in local.app_secret_keys : k => "app-${lower(replace(k, "_", "-"))}"
  }

  secret_values = merge(
    { (local.kv_secret_names.postgres_password) = module.database.administrator_password },
    var.enable_entra_sso ? { (local.kv_secret_names.entra_client_secret) = module.entra[0].client_secret } : {},
    var.enable_application_insights ? { (local.kv_secret_names.appinsights) = module.observability.application_insights_connection_string } : {},
    { for k, name in local.app_secret_kv_names : name => var.app_secrets[k] },
  )
  secret_names = concat(
    [local.kv_secret_names.postgres_password],
    var.enable_entra_sso ? [local.kv_secret_names.entra_client_secret] : [],
    var.enable_application_insights ? [local.kv_secret_names.appinsights] : [],
    values(local.app_secret_kv_names),
  )
}

module "secrets" {
  source = "./modules/secrets"

  name                     = local.names.key_vault
  location                 = var.location
  resource_group_name      = local.resource_group_name
  tenant_id                = data.azurerm_client_config.current.tenant_id
  sku_name                 = local.sku.key_vault_sku
  purge_protection_enabled = local.sku.kv_purge_protection
  deployer_object_id       = data.azurerm_client_config.current.object_id

  # Private mode: no public endpoint, unless the deployer needs a hole in the
  # firewall to write secrets from outside the VNet.
  public_network_access_enabled = !local.private || length(var.deployer_ip_ranges) > 0
  allowed_ip_ranges             = local.private ? var.deployer_ip_ranges : []
  private_endpoint              = local.private_endpoint.key_vault

  secret_names  = local.secret_names
  secret_values = local.secret_values
  tags          = local.tags
}

module "identity" {
  source = "./modules/identity"

  name                         = local.names.identity
  location                     = var.location
  resource_group_name          = local.resource_group_name
  acr_id                       = module.registry.id
  key_vault_id                 = module.secrets.id
  techdocs_container_id        = module.storage.container_id
  resource_graph_reader_scopes = var.resource_graph_reader_scopes
  tags                         = local.tags
}

locals {
  # Backstage runtime contract (see README "Runtime contract").
  app_env = merge(var.app_env, {
    POSTGRES_HOST            = module.database.fqdn
    POSTGRES_PORT            = "5432"
    POSTGRES_USER            = module.database.administrator_login
    POSTGRES_DB              = module.database.database_name
    TECHDOCS_STORAGE_ACCOUNT = module.storage.account_name
    TECHDOCS_CONTAINER       = module.storage.container_name
    AZURE_CLIENT_ID          = module.identity.client_id
    }, var.enable_entra_sso ? {
    AUTH_MICROSOFT_CLIENT_ID = module.entra[0].client_id
    AUTH_MICROSOFT_TENANT_ID = module.entra[0].tenant_id
  } : {})

  app_secret_env = merge(
    { POSTGRES_PASSWORD = module.secrets.secret_versionless_ids[local.kv_secret_names.postgres_password] },
    var.enable_entra_sso ? { AUTH_MICROSOFT_CLIENT_SECRET = module.secrets.secret_versionless_ids[local.kv_secret_names.entra_client_secret] } : {},
    var.enable_application_insights ? { APPLICATIONINSIGHTS_CONNECTION_STRING = module.secrets.secret_versionless_ids[local.kv_secret_names.appinsights] } : {},
    { for k, name in local.app_secret_kv_names : k => module.secrets.secret_versionless_ids[name] },
  )
}

module "compute" {
  source = "./modules/compute-aca"

  environment_name           = local.names.container_app_environment
  app_name                   = local.names.container_app
  location                   = var.location
  resource_group_name        = local.resource_group_name
  log_analytics_workspace_id = module.observability.log_analytics_workspace_id

  infrastructure_subnet_id       = local.private ? local.network.aca_subnet_id : null
  internal_load_balancer_enabled = local.private
  zone_redundancy_enabled        = local.private && var.sku_tier == "standard"
  private_dns_enabled            = local.private
  private_dns_vnet_id            = local.private ? local.network.vnet_id : null

  identity_id     = module.identity.id
  registry_server = module.registry.login_server
  wait_for        = module.identity.role_assignments_ready

  container_image   = var.container_image
  target_port       = var.target_port
  cpu               = local.sku.aca_cpu
  memory            = local.sku.aca_memory
  min_replicas      = local.sku.aca_min_replicas
  max_replicas      = local.sku.aca_max_replicas
  health_probes     = var.health_probes
  allowed_ip_ranges = local.private ? [] : var.allowed_ip_ranges

  # With Front Door, the custom domain and public URL live on Front Door.
  custom_domain     = var.enable_front_door ? null : var.custom_domain
  base_url_override = var.enable_front_door ? module.edge[0].base_url : null

  env        = local.app_env
  secret_env = local.app_secret_env

  tags = local.tags
}

module "edge" {
  source = "./modules/edge"
  count  = var.enable_front_door ? 1 : 0

  profile_name        = local.names.front_door_profile
  endpoint_name       = local.names.front_door_endpoint
  waf_policy_name     = local.names.waf_policy
  resource_group_name = local.resource_group_name
  location            = var.location

  container_app_environment_id = module.compute.environment_id
  origin_host_name             = module.compute.default_fqdn
  health_probe_path            = var.health_probes.enabled ? var.health_probes.readiness_path : "/"
  custom_domain_hostname       = try(var.custom_domain.hostname, null)

  tags = local.tags
}
