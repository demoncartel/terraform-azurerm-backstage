# Diagnostic settings and resource locks (hardening).
#
# Container Apps environment logs already flow to Log Analytics through the
# environment's log_analytics_workspace_id, so the environment has no
# separate diagnostic setting. Container Apps themselves expose metrics only.

locals {
  diagnostic_targets = merge(
    {
      log_analytics = {
        id      = module.observability.log_analytics_workspace_id
        logs    = true
        metrics = ["AllMetrics"]
      }
      key_vault = {
        id      = module.secrets.id
        logs    = true
        metrics = ["AllMetrics"]
      }
      container_registry = {
        id      = module.registry.id
        logs    = true
        metrics = ["AllMetrics"]
      }
      postgres = {
        id      = module.database.id
        logs    = true
        metrics = ["AllMetrics"]
      }
      storage_account = {
        id      = module.storage.account_id
        logs    = false
        metrics = ["Transaction"]
      }
      storage_blob = {
        id      = "${module.storage.account_id}/blobServices/default"
        logs    = true
        metrics = ["Transaction"]
      }
      container_app = {
        id      = module.compute.app_id
        logs    = false
        metrics = ["AllMetrics"]
      }
    },
    local.private ? {
      virtual_network = {
        id      = local.network.vnet_id
        logs    = true
        metrics = ["AllMetrics"]
      }
    } : {},
    local.private ? {
      for k, id in local.network.network_security_group_ids : "nsg_${k}" => {
        id      = id
        logs    = true
        metrics = []
      }
    } : {},
    var.enable_application_insights ? {
      application_insights = {
        id      = module.observability.application_insights_id
        logs    = true
        metrics = ["AllMetrics"]
      }
    } : {},
    var.enable_front_door ? {
      front_door = {
        id      = module.edge[0].profile_id
        logs    = true
        metrics = ["AllMetrics"]
      }
    } : {},
  )
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  for_each = var.enable_diagnostic_settings ? local.diagnostic_targets : {}

  name                       = "diag-to-${local.names.log_analytics}"
  target_resource_id         = each.value.id
  log_analytics_workspace_id = module.observability.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = each.value.logs ? [1] : []

    content {
      category_group = "allLogs"
    }
  }

  dynamic "enabled_metric" {
    for_each = each.value.metrics

    content {
      category = enabled_metric.value
    }
  }
}

locals {
  lock_targets = {
    postgres           = module.database.id
    key_vault          = module.secrets.id
    storage_account    = module.storage.account_id
    container_registry = module.registry.id
  }
}

resource "azurerm_management_lock" "this" {
  for_each = var.enable_resource_locks ? local.lock_targets : {}

  name       = "lock-${each.key}"
  scope      = each.value
  lock_level = "CanNotDelete"
  notes      = "Protects Backstage data. Set enable_resource_locks = false and apply before destroying."
}
