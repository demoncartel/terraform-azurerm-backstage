# identity

Submodule of `terraform-azurerm-backstage`. Not intended to be called directly.

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.40 |
| <a name="requirement_time"></a> [time](#requirement\_time) | ~> 0.12 |

### Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.40 |
| <a name="provider_time"></a> [time](#provider\_time) | ~> 0.12 |

### Resources

| Name | Type |
|------|------|
| [azurerm_role_assignment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |
| [time_sleep.rbac_propagation](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_acr_id"></a> [acr\_id](#input\_acr\_id) | Container registry ID; the identity gets AcrPull. | `string` | n/a | yes |
| <a name="input_key_vault_id"></a> [key\_vault\_id](#input\_key\_vault\_id) | Key Vault ID; the identity gets Key Vault Secrets User. | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region for all resources. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the user-assigned managed identity. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to deploy into. | `string` | n/a | yes |
| <a name="input_techdocs_container_id"></a> [techdocs\_container\_id](#input\_techdocs\_container\_id) | Resource Manager ID of the TechDocs blob container; the identity gets Storage Blob Data Contributor. | `string` | n/a | yes |
| <a name="input_rbac_propagation_wait"></a> [rbac\_propagation\_wait](#input\_rbac\_propagation\_wait) | How long to wait after creating role assignments. | `string` | `"60s"` | no |
| <a name="input_resource_graph_reader_scopes"></a> [resource\_graph\_reader\_scopes](#input\_resource\_graph\_reader\_scopes) | Subscription or management group IDs on which the identity gets Reader. | `list(string)` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every resource. | `map(string)` | `{}` | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_client_id"></a> [client\_id](#output\_client\_id) | Client ID of the managed identity. |
| <a name="output_id"></a> [id](#output\_id) | Resource ID of the managed identity. |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | Principal (object) ID of the managed identity. |
| <a name="output_role_assignments_ready"></a> [role\_assignments\_ready](#output\_role\_assignments\_ready) | Opaque value that becomes known once role assignments have propagated. Depend on it before using the identity. |
<!-- END_TF_DOCS -->
