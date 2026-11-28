# compute-aca

Submodule of `terraform-azurerm-backstage`. Not intended to be called directly.

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.40 |

### Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.40 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

### Resources

| Name | Type |
|------|------|
| [azurerm_container_app.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app) | resource |
| [azurerm_container_app_custom_domain.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_custom_domain) | resource |
| [azurerm_container_app_environment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment) | resource |
| [azurerm_container_app_environment_managed_certificate.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment_managed_certificate) | resource |
| [azurerm_private_dns_a_record.environment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_a_record) | resource |
| [azurerm_private_dns_zone.environment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_zone) | resource |
| [azurerm_private_dns_zone_virtual_network_link.environment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_zone_virtual_network_link) | resource |
| [terraform_data.wait_for_identity](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_app_name"></a> [app\_name](#input\_app\_name) | Name of the Container App (max 32 characters, lowercase alphanumerics and '-'). | `string` | n/a | yes |
| <a name="input_container_image"></a> [container\_image](#input\_container\_image) | Full container image reference including tag or digest. | `string` | n/a | yes |
| <a name="input_cpu"></a> [cpu](#input\_cpu) | vCPU per replica. | `number` | n/a | yes |
| <a name="input_environment_name"></a> [environment\_name](#input\_environment\_name) | Name of the Container Apps environment. | `string` | n/a | yes |
| <a name="input_health_probes"></a> [health\_probes](#input\_health\_probes) | HTTP health probe settings. | <pre>object({<br/>    enabled               = bool<br/>    liveness_path         = string<br/>    readiness_path        = string<br/>    initial_delay_seconds = number<br/>  })</pre> | n/a | yes |
| <a name="input_identity_id"></a> [identity\_id](#input\_identity\_id) | User-assigned managed identity attached to the app; used for image pull and Key Vault references. | `string` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Azure region for all resources. | `string` | n/a | yes |
| <a name="input_log_analytics_workspace_id"></a> [log\_analytics\_workspace\_id](#input\_log\_analytics\_workspace\_id) | Log Analytics workspace that receives environment logs. | `string` | n/a | yes |
| <a name="input_max_replicas"></a> [max\_replicas](#input\_max\_replicas) | Maximum replica count. | `number` | n/a | yes |
| <a name="input_memory"></a> [memory](#input\_memory) | Memory per replica, e.g. 1Gi. Must be a valid pair with cpu for the Consumption profile. | `string` | n/a | yes |
| <a name="input_min_replicas"></a> [min\_replicas](#input\_min\_replicas) | Minimum replica count. | `number` | n/a | yes |
| <a name="input_registry_server"></a> [registry\_server](#input\_registry\_server) | Login server of the container registry the identity can pull from. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group to deploy into. | `string` | n/a | yes |
| <a name="input_allowed_ip_ranges"></a> [allowed\_ip\_ranges](#input\_allowed\_ip\_ranges) | CIDR ranges allowed to reach ingress. Empty allows all. | `list(string)` | `[]` | no |
| <a name="input_base_url_override"></a> [base\_url\_override](#input\_base\_url\_override) | Public base URL (scheme + host, no trailing slash) when the app is served from a custom domain or Front Door. | `string` | `null` | no |
| <a name="input_custom_domain"></a> [custom\_domain](#input\_custom\_domain) | Custom hostname bound directly to the Container App. certificate\_id is an existing Container Apps environment certificate; when null a managed certificate is requested. | <pre>object({<br/>    hostname       = string<br/>    certificate_id = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_env"></a> [env](#input\_env) | Plain (non-secret) environment variables. APP\_BASE\_URL and BACKEND\_BASE\_URL are added by this module. | `map(string)` | `{}` | no |
| <a name="input_infrastructure_subnet_id"></a> [infrastructure\_subnet\_id](#input\_infrastructure\_subnet\_id) | Subnet delegated to Microsoft.App/environments. Null for a Microsoft-managed network (public mode). | `string` | `null` | no |
| <a name="input_internal_load_balancer_enabled"></a> [internal\_load\_balancer\_enabled](#input\_internal\_load\_balancer\_enabled) | Make the environment internal-only. Only used with infrastructure\_subnet\_id. | `bool` | `false` | no |
| <a name="input_private_dns_enabled"></a> [private\_dns\_enabled](#input\_private\_dns\_enabled) | Create a private DNS zone for the environment's default domain, linked to private\_dns\_vnet\_id. Use with internal environments. | `bool` | `false` | no |
| <a name="input_private_dns_vnet_id"></a> [private\_dns\_vnet\_id](#input\_private\_dns\_vnet\_id) | VNet to link the environment's private DNS zone to. Required when private\_dns\_enabled is true. | `string` | `null` | no |
| <a name="input_secret_env"></a> [secret\_env](#input\_secret\_env) | Environment variables sourced from Key Vault: env var name => versionless Key Vault secret ID. | `map(string)` | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every resource. | `map(string)` | `{}` | no |
| <a name="input_target_port"></a> [target\_port](#input\_target\_port) | Port the container listens on. | `number` | `7007` | no |
| <a name="input_wait_for"></a> [wait\_for](#input\_wait\_for) | Any value that must be known before the app is created (e.g. the identity module's role\_assignments\_ready output). | `string` | `null` | no |
| <a name="input_zone_redundancy_enabled"></a> [zone\_redundancy\_enabled](#input\_zone\_redundancy\_enabled) | Spread the environment across availability zones. Only used with infrastructure\_subnet\_id. | `bool` | `false` | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_app_id"></a> [app\_id](#output\_app\_id) | Resource ID of the Container App. |
| <a name="output_app_name"></a> [app\_name](#output\_app\_name) | Name of the Container App. |
| <a name="output_base_url"></a> [base\_url](#output\_base\_url) | Base URL Backstage is served from. |
| <a name="output_custom_domain_verification_id"></a> [custom\_domain\_verification\_id](#output\_custom\_domain\_verification\_id) | Value for the asuid.<hostname> TXT record that proves custom domain ownership. |
| <a name="output_default_fqdn"></a> [default\_fqdn](#output\_default\_fqdn) | Default FQDN of the app, derived from the environment. |
| <a name="output_environment_default_domain"></a> [environment\_default\_domain](#output\_environment\_default\_domain) | Default domain of the Container Apps environment. |
| <a name="output_environment_id"></a> [environment\_id](#output\_environment\_id) | Resource ID of the Container Apps environment. |
| <a name="output_environment_static_ip_address"></a> [environment\_static\_ip\_address](#output\_environment\_static\_ip\_address) | Static IP of the environment (private IP for internal environments). |
| <a name="output_managed_certificate_id"></a> [managed\_certificate\_id](#output\_managed\_certificate\_id) | ID of the managed certificate for the custom domain, or null. |
<!-- END_TF_DOCS -->
