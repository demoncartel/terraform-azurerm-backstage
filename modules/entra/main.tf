data "azuread_client_config" "current" {}

data "azuread_application_published_app_ids" "well_known" {}

data "azuread_service_principal" "msgraph" {
  client_id = data.azuread_application_published_app_ids.well_known.result["MicrosoftGraph"]
}

locals {
  graph             = data.azuread_service_principal.msgraph
  delegated_scopes  = ["openid", "profile", "email", "offline_access", "User.Read"]
  application_roles = var.enable_msgraph_ingestion ? ["User.Read.All", "GroupMember.Read.All"] : []

  owners = distinct(concat([data.azuread_client_config.current.object_id], var.owners))
}

resource "azuread_application" "this" {
  display_name     = var.display_name
  sign_in_audience = "AzureADMyOrg"
  owners           = local.owners
  notes            = "Backstage sign-in (Microsoft auth provider). Managed by Terraform."

  web {
    homepage_url  = var.base_url
    redirect_uris = [var.redirect_uri]

    implicit_grant {
      access_token_issuance_enabled = false
      id_token_issuance_enabled     = false
    }
  }

  required_resource_access {
    resource_app_id = local.graph.client_id

    dynamic "resource_access" {
      for_each = local.delegated_scopes

      content {
        id   = local.graph.oauth2_permission_scope_ids[resource_access.value]
        type = "Scope"
      }
    }

    dynamic "resource_access" {
      for_each = local.application_roles

      content {
        id   = local.graph.app_role_ids[resource_access.value]
        type = "Role"
      }
    }
  }
}

resource "azuread_service_principal" "this" {
  client_id = azuread_application.this.client_id
  owners    = local.owners
}

resource "time_rotating" "client_secret" {
  rotation_days = var.client_secret_rotation_days
}

resource "azuread_application_password" "this" {
  application_id = azuread_application.this.id
  display_name   = "backstage-${time_rotating.client_secret.id}"
  # Valid for one rotation period plus a grace period, so the old secret keeps
  # working until the next apply after the rotation date replaces it.
  end_date = timeadd(time_rotating.client_secret.rotation_rfc3339, "${var.client_secret_grace_days * 24}h")

  rotate_when_changed = {
    rotation = time_rotating.client_secret.id
  }
}

# Optional admin consent. Needs a deployer with Privileged Role Administrator
# (or Cloud Application Administrator for delegated grants); otherwise grant
# consent manually in the Entra portal.
resource "azuread_service_principal_delegated_permission_grant" "graph" {
  count = var.grant_admin_consent ? 1 : 0

  service_principal_object_id          = azuread_service_principal.this.object_id
  resource_service_principal_object_id = local.graph.object_id
  claim_values                         = local.delegated_scopes
}

resource "azuread_app_role_assignment" "graph" {
  for_each = var.grant_admin_consent ? toset(local.application_roles) : toset([])

  app_role_id         = local.graph.app_role_ids[each.value]
  principal_object_id = azuread_service_principal.this.object_id
  resource_object_id  = local.graph.object_id
}
