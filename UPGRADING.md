# Upgrade guide

## General procedure

1. Read the [CHANGELOG](CHANGELOG.md) entries between your version and the
   target. Major versions can contain breaking changes; minor and patch
   versions do not.
2. Bump the `?ref=` of the module source and run `terraform init -upgrade`.
3. Run `terraform plan` and read it in full. Stop if any of these would be
   **replaced** (`-/+`), unless the CHANGELOG says to expect it:
   `azurerm_postgresql_flexible_server`, `azurerm_key_vault`,
   `azurerm_storage_account`, `azurerm_container_app_environment`,
   `azuread_application`.
4. Apply in a non-production environment first.

## Changes that replace resources (and how to avoid surprises)

| Change | Effect | Guidance |
|---|---|---|
| `name_prefix`, `environment` | Renames, so replaces almost everything, including the database. | Treat as a new deployment. Migrate data with `pg_dump`/`pg_restore`. |
| `network_mode` public ⇄ private | Replaces the Container Apps environment and app, and moves Postgres into or out of the VNet (replacement). | Plan a maintenance window; back up Postgres first. |
| `resource_group_name` | Moves to a different group: replaces everything. | As above. |
| `sku_tier` small → standard | Postgres SKU and storage change in place. In private mode ACR is already Premium; in public mode ACR goes Basic → Standard in place. Storage replication changes LRS → ZRS (Azure performs a conversion). | Safe, but expect a short Postgres restart. |
| `enable_entra_sso` true → false | Deletes the app registration. Re-enabling creates a **new** client ID. | Avoid toggling in production. |
| `vnet_address_space` | Replaces the VNet, subnets and everything in them. | Pick the range once. |

## Removing the platform

`enable_resource_locks = true` adds `CanNotDelete` locks. To destroy, first
apply with `enable_resource_locks = false`, then `terraform destroy`.

Key Vault purge protection is on for `sku_tier = "standard"`, so a destroyed
vault stays soft-deleted for 7 days and its name cannot be reused in that
time. The random name suffix means a redeploy is not blocked.

## Version notes

### 1.0.0

First stable release. No upgrade steps from pre-release versions are
supported; redeploy instead.
