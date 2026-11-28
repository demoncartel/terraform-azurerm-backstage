locals {
  module_name = "terraform-azurerm-backstage"

  # ---------------------------------------------------------------------------
  # Naming (CAF abbreviations). Globally unique names get a random suffix.
  # name_prefix (<=10) and environment (<=8) are validated as lowercase
  # alphanumerics, so the only hyphens are the ones added here.
  # ---------------------------------------------------------------------------
  base    = "${var.name_prefix}-${var.environment}"
  compact = "${var.name_prefix}${var.environment}"
  suffix  = random_string.suffix.result

  names = {
    resource_group            = "rg-${local.base}"
    log_analytics             = "log-${local.base}"
    application_insights      = "appi-${local.base}"
    identity                  = "id-${local.base}"
    virtual_network           = "vnet-${local.base}"
    front_door_profile        = "afd-${local.base}"
    front_door_endpoint       = "fde-${local.base}"
    waf_policy                = "waf${local.compact}"
    container_app_environment = "cae-${local.base}"
    container_app             = "ca-${local.base}"
    postgres                  = "psql-${local.base}-${local.suffix}"
    key_vault                 = "kv-${substr(local.compact, 0, 14)}-${local.suffix}"
    container_registry        = "cr${local.compact}${local.suffix}"
    storage_account           = "st${substr(local.compact, 0, 16)}${local.suffix}"
  }

  # ---------------------------------------------------------------------------
  # SKU map. Names checked against azurerm 4.x and current Azure docs.
  # ---------------------------------------------------------------------------
  sku_map = {
    small = {
      postgres_sku        = "B_Standard_B1ms"
      postgres_storage_mb = 32768
      aca_cpu             = 0.5
      aca_memory          = "1Gi"
      aca_min_replicas    = 1
      aca_max_replicas    = 3
      acr_sku             = "Basic"
      key_vault_sku       = "standard"
      storage_replication = "LRS"
      kv_purge_protection = false
    }
    standard = {
      postgres_sku        = "GP_Standard_D2ds_v5"
      postgres_storage_mb = 65536
      aca_cpu             = 1
      aca_memory          = "2Gi"
      aca_min_replicas    = 2
      aca_max_replicas    = 5
      acr_sku             = "Standard"
      key_vault_sku       = "standard"
      storage_replication = "ZRS"
      kv_purge_protection = true
    }
  }

  sku     = local.sku_map[var.sku_tier]
  private = var.network_mode == "private"
  # Private endpoints on ACR need the Premium SKU.
  acr_sku = local.private ? "Premium" : local.sku.acr_sku

  tags = merge(var.tags, {
    managed-by  = "terraform"
    module      = local.module_name
    environment = var.environment
  })

  resource_group_name = var.resource_group_name == null ? azurerm_resource_group.this[0].name : data.azurerm_resource_group.existing[0].name

  # ---------------------------------------------------------------------------
  # Key Vault secrets
  # ---------------------------------------------------------------------------
  kv_secret_names = {
    postgres_password   = "postgres-admin-password"
    appinsights         = "applicationinsights-connection-string"
    entra_client_secret = "entra-client-secret"
  }
}
