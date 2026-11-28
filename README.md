# terraform-azurerm-backstage

An opinionated Terraform module that deploys the hosting platform for a
[Backstage](https://backstage.io) developer portal on Azure: Container Apps,
PostgreSQL Flexible Server, Key Vault, Container Registry, TechDocs storage,
Log Analytics and an Entra ID app registration for SSO.

> Status: under construction. See [Plan.md](Plan.md).

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~> 3.4 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.40 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.6 |
| <a name="requirement_time"></a> [time](#requirement\_time) | ~> 0.12 |

### Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.81.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.9.1 |

### Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_compute"></a> [compute](#module\_compute) | ./modules/compute-aca | n/a |
| <a name="module_database"></a> [database](#module\_database) | ./modules/database | n/a |
| <a name="module_entra"></a> [entra](#module\_entra) | ./modules/entra | n/a |
| <a name="module_identity"></a> [identity](#module\_identity) | ./modules/identity | n/a |
| <a name="module_observability"></a> [observability](#module\_observability) | ./modules/observability | n/a |
| <a name="module_registry"></a> [registry](#module\_registry) | ./modules/registry | n/a |
| <a name="module_secrets"></a> [secrets](#module\_secrets) | ./modules/secrets | n/a |
| <a name="module_storage"></a> [storage](#module\_storage) | ./modules/storage | n/a |

### Resources

| Name | Type |
|------|------|
| [azurerm_resource_group.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [random_string.suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |
| [azurerm_resource_group.existing](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resource_group) | data source |

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Short workload prefix used in every resource name, e.g. `bstg`. 2-10 lowercase alphanumerics, starting with a letter. | `string` | n/a | yes |
| <a name="input_allowed_ip_ranges"></a> [allowed\_ip\_ranges](#input\_allowed\_ip\_ranges) | Public mode: CIDR ranges allowed to reach the Backstage ingress. Empty allows the internet. | `list(string)` | `[]` | no |
| <a name="input_container_image"></a> [container\_image](#input\_container\_image) | Full Backstage container image reference including tag or digest, e.g. `crexample.azurecr.io/backstage:1.2.3`. Defaults to the Container Apps hello-world image (which listens on port 80; set target\_port and health\_probes accordingly). | `string` | `"mcr.microsoft.com/k8se/quickstart:latest"` | no |
| <a name="input_enable_application_insights"></a> [enable\_application\_insights](#input\_enable\_application\_insights) | Create a workspace-based Application Insights component and pass its connection string to the app as `APPLICATIONINSIGHTS_CONNECTION_STRING`. | `bool` | `false` | no |
| <a name="input_enable_entra_sso"></a> [enable\_entra\_sso](#input\_enable\_entra\_sso) | Create an Entra ID app registration for the Backstage Microsoft auth provider and pass its credentials to the app. | `bool` | `true` | no |
| <a name="input_enable_msgraph_ingestion"></a> [enable\_msgraph\_ingestion](#input\_enable\_msgraph\_ingestion) | Add Microsoft Graph application permissions (User.Read.All, GroupMember.Read.All) for the msgraph catalog provider. Needs admin consent. | `bool` | `false` | no |
| <a name="input_entra_grant_admin_consent"></a> [entra\_grant\_admin\_consent](#input\_entra\_grant\_admin\_consent) | Grant admin consent for the Graph permissions from Terraform. The deploying identity then needs Privileged Role Administrator; leave false to consent manually in the Entra portal. | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource names and tags, e.g. `dev`, `prod`. 1-8 lowercase alphanumerics. | `string` | `"dev"` | no |
| <a name="input_health_probes"></a> [health\_probes](#input\_health\_probes) | Container health probes. Paths default to Backstage's root health service endpoints. | <pre>object({<br/>    enabled               = optional(bool, true)<br/>    liveness_path         = optional(string, "/.backstage/health/v1/liveness")<br/>    readiness_path        = optional(string, "/.backstage/health/v1/readiness")<br/>    initial_delay_seconds = optional(number, 10)<br/>  })</pre> | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for all resources. | `string` | `"uksouth"` | no |
| <a name="input_resource_graph_reader_scopes"></a> [resource\_graph\_reader\_scopes](#input\_resource\_graph\_reader\_scopes) | Subscription (`/subscriptions/<id>`) or management group (`/providers/Microsoft.Management/managementGroups/<id>`) IDs on which the Backstage identity gets Reader, for Azure Resource Graph ingestion. | `list(string)` | `[]` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Existing resource group to deploy into. When null, the module creates `rg-<prefix>-<environment>`. | `string` | `null` | no |
| <a name="input_sku_tier"></a> [sku\_tier](#input\_sku\_tier) | Size of the platform: `small` (dev/demo) or `standard` (production). Maps to Postgres, Container Apps, ACR and storage SKUs in locals.tf. | `string` | `"small"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags added to every taggable resource. The module always adds `managed-by`, `module` and `environment`. | `map(string)` | `{}` | no |
| <a name="input_target_port"></a> [target\_port](#input\_target\_port) | Port the container listens on. Backstage's backend listens on 7007. | `number` | `7007` | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_acr_login_server"></a> [acr\_login\_server](#output\_acr\_login\_server) | Login server of the container registry to push the Backstage image to. |
| <a name="output_backstage_url"></a> [backstage\_url](#output\_backstage\_url) | Base URL Backstage is served from. |
| <a name="output_container_app_environment_id"></a> [container\_app\_environment\_id](#output\_container\_app\_environment\_id) | Resource ID of the Container Apps environment. |
| <a name="output_container_app_name"></a> [container\_app\_name](#output\_container\_app\_name) | Name of the Backstage Container App. |
| <a name="output_entra_client_id"></a> [entra\_client\_id](#output\_entra\_client\_id) | Client ID of the Backstage Entra app registration, or null when SSO is disabled. |
| <a name="output_entra_redirect_uri"></a> [entra\_redirect\_uri](#output\_entra\_redirect\_uri) | Redirect URI registered for the Backstage Microsoft auth provider, or null when SSO is disabled. |
| <a name="output_entra_tenant_id"></a> [entra\_tenant\_id](#output\_entra\_tenant\_id) | Tenant ID of the Backstage Entra app registration, or null when SSO is disabled. |
| <a name="output_key_vault_uri"></a> [key\_vault\_uri](#output\_key\_vault\_uri) | URI of the Key Vault holding Backstage secrets. |
| <a name="output_managed_identity_client_id"></a> [managed\_identity\_client\_id](#output\_managed\_identity\_client\_id) | Client ID of the Backstage user-assigned managed identity (set as AZURE\_CLIENT\_ID in the app). |
| <a name="output_managed_identity_principal_id"></a> [managed\_identity\_principal\_id](#output\_managed\_identity\_principal\_id) | Principal ID of the Backstage managed identity, for granting further roles. |
| <a name="output_postgres_fqdn"></a> [postgres\_fqdn](#output\_postgres\_fqdn) | FQDN of the PostgreSQL Flexible Server. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Resource group containing the platform. |
| <a name="output_techdocs_container"></a> [techdocs\_container](#output\_techdocs\_container) | Name of the TechDocs blob container. |
| <a name="output_techdocs_storage_account"></a> [techdocs\_storage\_account](#output\_techdocs\_storage\_account) | Name of the TechDocs storage account. |
<!-- END_TF_DOCS -->
