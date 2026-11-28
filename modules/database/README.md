# database

Submodule of `terraform-azurerm-backstage`. Not intended to be called directly.

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.40 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.6 |

### Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.40 |
| <a name="provider_random"></a> [random](#provider\_random) | ~> 3.6 |

### Resources

| Name | Type |
|------|------|
| [azurerm_postgresql_flexible_server.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server) | resource |
| [azurerm_postgresql_flexible_server_database.backstage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server_database) | resource |
| [azurerm_postgresql_flexible_server_firewall_rule.azure_services](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/postgresql_flexible_server_firewall_rule) | resource |
| [random_password.admin](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_location"></a> [location](#input\_location) | Azure region for all resources. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Globally unique server name. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to deploy into. | `string` | n/a | yes |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | Flexible Server SKU, e.g. B\_Standard\_B1ms or GP\_Standard\_D2ds\_v5. | `string` | n/a | yes |
| <a name="input_administrator_login"></a> [administrator\_login](#input\_administrator\_login) | Administrator login name. | `string` | `"backstageadmin"` | no |
| <a name="input_allow_azure_services"></a> [allow\_azure\_services](#input\_allow\_azure\_services) | In public mode, add the firewall rule that allows connections from Azure services. | `bool` | `true` | no |
| <a name="input_backup_retention_days"></a> [backup\_retention\_days](#input\_backup\_retention\_days) | Backup retention in days (7-35). | `number` | `7` | no |
| <a name="input_database_name"></a> [database\_name](#input\_database\_name) | Name of the database to create for Backstage. | `string` | `"backstage"` | no |
| <a name="input_postgres_version"></a> [postgres\_version](#input\_postgres\_version) | PostgreSQL major version. | `string` | `"16"` | no |
| <a name="input_public_network_access_enabled"></a> [public\_network\_access\_enabled](#input\_public\_network\_access\_enabled) | Allow access over the public endpoint. | `bool` | `true` | no |
| <a name="input_storage_mb"></a> [storage\_mb](#input\_storage\_mb) | Storage size in MB. | `number` | `32768` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every resource. | `map(string)` | `{}` | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_administrator_login"></a> [administrator\_login](#output\_administrator\_login) | Administrator login name. |
| <a name="output_administrator_password"></a> [administrator\_password](#output\_administrator\_password) | Generated administrator password. |
| <a name="output_database_name"></a> [database\_name](#output\_database\_name) | Name of the Backstage database. |
| <a name="output_fqdn"></a> [fqdn](#output\_fqdn) | FQDN of the server. |
| <a name="output_id"></a> [id](#output\_id) | Resource ID of the server. |
<!-- END_TF_DOCS -->
