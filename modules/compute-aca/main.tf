locals {
  # The FQDN of an app with external ingress is "<app>.<environment default domain>"
  # (also for internal-load-balancer environments, where it resolves only inside
  # the VNet). Computing it from the environment, not the app, lets callers
  # derive URLs such as Entra redirect URIs before the app exists.
  default_fqdn = "${var.app_name}.${azurerm_container_app_environment.this.default_domain}"
  base_url = coalesce(
    var.base_url_override,
    var.custom_domain == null ? null : "https://${var.custom_domain.hostname}",
    "https://${local.default_fqdn}",
  )

  env = merge(var.env, {
    APP_BASE_URL     = local.base_url
    BACKEND_BASE_URL = local.base_url
  })

  # Container Apps secret names: lowercase alphanumerics and '-'.
  secrets = {
    for env_name, kv_id in var.secret_env : env_name => {
      name  = lower(replace(env_name, "_", "-"))
      kv_id = kv_id
    }
  }
}

resource "azurerm_container_app_environment" "this" {
  name                       = var.environment_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  log_analytics_workspace_id = var.log_analytics_workspace_id

  infrastructure_subnet_id       = var.infrastructure_subnet_id
  internal_load_balancer_enabled = var.infrastructure_subnet_id == null ? null : var.internal_load_balancer_enabled
  zone_redundancy_enabled        = var.infrastructure_subnet_id == null ? null : var.zone_redundancy_enabled

  # A workload-profiles environment running only the serverless Consumption
  # profile: same billing as consumption-only, but a smaller (/27) minimum
  # infrastructure subnet and room to add dedicated profiles later.
  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }

  tags = var.tags

  lifecycle {
    ignore_changes = [infrastructure_resource_group_name]
  }
}

# Makes the app wait until the identity's role assignments have propagated,
# otherwise the first revision can fail to pull the image or read secrets.
resource "terraform_data" "wait_for_identity" {
  input = var.wait_for
}

resource "azurerm_container_app" "this" {
  name                         = var.app_name
  container_app_environment_id = azurerm_container_app_environment.this.id
  resource_group_name          = var.resource_group_name
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"
  tags                         = var.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [var.identity_id]
  }

  registry {
    server   = var.registry_server
    identity = var.identity_id
  }

  dynamic "secret" {
    for_each = local.secrets

    content {
      name                = secret.value.name
      key_vault_secret_id = secret.value.kv_id
      identity            = var.identity_id
    }
  }

  ingress {
    external_enabled           = true
    target_port                = var.target_port
    transport                  = "auto"
    allow_insecure_connections = false

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }

    dynamic "ip_security_restriction" {
      for_each = var.allowed_ip_ranges

      content {
        name             = "allow-${ip_security_restriction.key}"
        action           = "Allow"
        ip_address_range = ip_security_restriction.value
      }
    }
  }

  template {
    min_replicas = var.min_replicas
    max_replicas = var.max_replicas

    container {
      name   = "backstage"
      image  = var.container_image
      cpu    = var.cpu
      memory = var.memory

      dynamic "env" {
        for_each = local.env

        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = local.secrets

        content {
          name        = env.key
          secret_name = env.value.name
        }
      }

      dynamic "liveness_probe" {
        for_each = var.health_probes.enabled ? [1] : []

        content {
          transport               = "HTTP"
          port                    = var.target_port
          path                    = var.health_probes.liveness_path
          initial_delay           = var.health_probes.initial_delay_seconds
          interval_seconds        = 10
          timeout                 = 5
          failure_count_threshold = 3
        }
      }

      dynamic "readiness_probe" {
        for_each = var.health_probes.enabled ? [1] : []

        content {
          transport               = "HTTP"
          port                    = var.target_port
          path                    = var.health_probes.readiness_path
          initial_delay           = var.health_probes.initial_delay_seconds
          interval_seconds        = 10
          timeout                 = 5
          failure_count_threshold = 3
        }
      }

      dynamic "startup_probe" {
        for_each = var.health_probes.enabled ? [1] : []

        content {
          transport               = "HTTP"
          port                    = var.target_port
          path                    = var.health_probes.liveness_path
          interval_seconds        = 10
          timeout                 = 5
          failure_count_threshold = 30
        }
      }
    }
  }

  depends_on = [terraform_data.wait_for_identity]
}

# -----------------------------------------------------------------------------
# Custom domain (only when Front Door is not in front of the app).
# Prerequisites in DNS, before apply:
#   CNAME <hostname>       -> <default_fqdn>
#   TXT   asuid.<hostname> -> <custom_domain_verification_id> (output)
# -----------------------------------------------------------------------------
resource "azurerm_container_app_custom_domain" "this" {
  count = var.custom_domain == null ? 0 : 1

  name             = var.custom_domain.hostname
  container_app_id = azurerm_container_app.this.id

  container_app_environment_certificate_id = var.custom_domain.certificate_id
  certificate_binding_type                 = var.custom_domain.certificate_id == null ? null : "SniEnabled"

  lifecycle {
    # With a managed certificate the binding is completed outside Terraform
    # (see README "Custom domains"); do not undo it on the next apply.
    ignore_changes = [certificate_binding_type, container_app_environment_certificate_id]
  }
}

resource "azurerm_container_app_environment_managed_certificate" "this" {
  count = var.custom_domain != null && try(var.custom_domain.certificate_id, null) == null ? 1 : 0

  name                         = replace(var.custom_domain.hostname, ".", "-")
  container_app_environment_id = azurerm_container_app_environment.this.id
  subject_name                 = var.custom_domain.hostname
  domain_control_validation    = "CNAME"
  tags                         = var.tags

  depends_on = [azurerm_container_app_custom_domain.this]
}

# -----------------------------------------------------------------------------
# Internal environment: resolve "*.<default domain>" to the environment's
# private IP inside the VNet.
# -----------------------------------------------------------------------------
resource "azurerm_private_dns_zone" "environment" {
  count = var.private_dns_enabled ? 1 : 0

  name                = azurerm_container_app_environment.this.default_domain
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "environment" {
  count = var.private_dns_enabled ? 1 : 0

  name                  = "link-cae"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.environment[0].name
  virtual_network_id    = var.private_dns_vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

resource "azurerm_private_dns_a_record" "environment" {
  for_each = var.private_dns_enabled ? toset(["*", "@"]) : toset([])

  name                = each.value
  zone_name           = azurerm_private_dns_zone.environment[0].name
  resource_group_name = var.resource_group_name
  ttl                 = 300
  records             = [azurerm_container_app_environment.this.static_ip_address]
  tags                = var.tags
}
