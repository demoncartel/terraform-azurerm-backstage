# entra

Submodule of `terraform-azurerm-backstage`. Not intended to be called directly.

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~> 3.4 |
| <a name="requirement_time"></a> [time](#requirement\_time) | ~> 0.12 |

### Providers

| Name | Version |
|------|---------|
| <a name="provider_azuread"></a> [azuread](#provider\_azuread) | ~> 3.4 |
| <a name="provider_time"></a> [time](#provider\_time) | ~> 0.12 |

### Resources

| Name | Type |
|------|------|
| [azuread_app_role_assignment.graph](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/app_role_assignment) | resource |
| [azuread_application.this](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application) | resource |
| [azuread_application_password.this](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application_password) | resource |
| [azuread_service_principal.this](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azuread_service_principal_delegated_permission_grant.graph](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal_delegated_permission_grant) | resource |
| [time_rotating.client_secret](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/rotating) | resource |
| [azuread_application_published_app_ids.well_known](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/application_published_app_ids) | data source |
| [azuread_client_config.current](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/client_config) | data source |
| [azuread_service_principal.msgraph](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/service_principal) | data source |

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_base_url"></a> [base\_url](#input\_base\_url) | Backstage base URL, used as the homepage URL. | `string` | n/a | yes |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Display name of the app registration. | `string` | n/a | yes |
| <a name="input_redirect_uri"></a> [redirect\_uri](#input\_redirect\_uri) | OAuth redirect URI for the Backstage Microsoft auth provider. | `string` | n/a | yes |
| <a name="input_client_secret_grace_days"></a> [client\_secret\_grace\_days](#input\_client\_secret\_grace\_days) | Days the current client secret stays valid after its rotation date. | `number` | `30` | no |
| <a name="input_client_secret_rotation_days"></a> [client\_secret\_rotation\_days](#input\_client\_secret\_rotation\_days) | Rotate the client secret on the first apply after this many days. | `number` | `180` | no |
| <a name="input_enable_msgraph_ingestion"></a> [enable\_msgraph\_ingestion](#input\_enable\_msgraph\_ingestion) | Add Microsoft Graph application permissions User.Read.All and GroupMember.Read.All for the Backstage msgraph catalog provider. | `bool` | `false` | no |
| <a name="input_grant_admin_consent"></a> [grant\_admin\_consent](#input\_grant\_admin\_consent) | Grant admin consent for the requested Graph permissions from Terraform. Requires a privileged deployer. | `bool` | `false` | no |
| <a name="input_owners"></a> [owners](#input\_owners) | Additional owner object IDs. The deploying identity is always an owner. | `list(string)` | `[]` | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_application_object_id"></a> [application\_object\_id](#output\_application\_object\_id) | Object ID of the app registration. |
| <a name="output_client_id"></a> [client\_id](#output\_client\_id) | Application (client) ID. |
| <a name="output_client_secret"></a> [client\_secret](#output\_client\_secret) | Current client secret. |
| <a name="output_service_principal_object_id"></a> [service\_principal\_object\_id](#output\_service\_principal\_object\_id) | Object ID of the service principal. |
| <a name="output_tenant_id"></a> [tenant\_id](#output\_tenant\_id) | Tenant ID of the app registration. |
<!-- END_TF_DOCS -->
