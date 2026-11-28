resource "azurerm_user_assigned_identity" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

locals {
  # Fixed keys so for_each is known at plan time even when scopes are not.
  core_assignments = {
    acr_pull = {
      scope = var.acr_id
      role  = "AcrPull"
    }
    key_vault_secrets_user = {
      scope = var.key_vault_id
      role  = "Key Vault Secrets User"
    }
    techdocs_blob_contributor = {
      scope = var.techdocs_container_id
      role  = "Storage Blob Data Contributor"
    }
  }

  reader_assignments = {
    for scope in var.resource_graph_reader_scopes : "reader:${scope}" => {
      scope = scope
      role  = "Reader"
    }
  }
}

resource "azurerm_role_assignment" "this" {
  for_each = merge(local.core_assignments, local.reader_assignments)

  scope                            = each.value.scope
  role_definition_name             = each.value.role
  principal_id                     = azurerm_user_assigned_identity.this.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

# Give role assignments time to propagate before the app tries to use them.
resource "time_sleep" "rbac_propagation" {
  create_duration = var.rbac_propagation_wait

  triggers = {
    for k, ra in azurerm_role_assignment.this : k => ra.id
  }
}
