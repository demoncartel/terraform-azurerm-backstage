# terraform-azurerm-backstage

An opinionated Terraform module that deploys the hosting platform for a
[Backstage](https://backstage.io) developer portal on Azure in a single
`terraform apply`: Container Apps, PostgreSQL Flexible Server, Key Vault,
Container Registry, TechDocs blob storage, Log Analytics and an Entra ID app
registration for SSO.

The module hosts Backstage; it does not build it. Scaffold your app with
`npx @backstage/create-app`, build a container image, and pass the image
reference in `container_image`.

## Architecture

```
                 Entra ID app registration (SSO)
                              │
Users ──HTTPS──► Container App "backstage" (port 7007)
                   │  user-assigned managed identity
                   ├──► PostgreSQL Flexible Server
                   ├──► Key Vault (secrets via Key Vault references)
                   ├──► Storage account / blob container "techdocs"
                   ├──► Azure Container Registry (image pull)
                   └──► (optional) Reader on subscriptions → Resource Graph
                 Container Apps Environment ──► Log Analytics
```

| `network_mode` | Shape |
|---|---|
| `public` (default) | Public endpoints, RBAC everywhere, optional ingress IP allow-list. For demos and dev. |
| `private` | VNet; internal Container Apps environment; VNet-integrated Postgres; Key Vault, storage and ACR behind private endpoints with public access disabled. |

Design decisions are recorded in [`docs/decisions`](docs/decisions).

## Usage

```hcl
provider "azurerm" {
  features {}
  storage_use_azuread = true # the TechDocs account has shared keys disabled
}

provider "azuread" {}

module "backstage" {
  source = "github.com/demoncartel/terraform-azurerm-backstage?ref=v1.0.0"

  name_prefix     = "bstg"
  environment     = "prod"
  location        = "uksouth"
  sku_tier        = "standard"
  container_image = "crbstgprodabc123.azurecr.io/backstage:1.0.0"

  resource_graph_reader_scopes = ["/subscriptions/00000000-0000-0000-0000-000000000000"]

  app_secrets = {
    GITHUB_TOKEN = var.github_token
  }
}
```

See [`examples/minimal`](examples/minimal) and [`examples/private`](examples/private).

### Deployer permissions

The identity running Terraform needs:

- `Owner`, or `Contributor` + `Role Based Access Control Administrator`, on the
  target subscription or resource group (the module creates role assignments).
- With `enable_entra_sso = true`: permission to create app registrations
  (`Application Developer`, or the default "users can register applications"
  tenant setting). With `entra_grant_admin_consent = true`: `Privileged Role
  Administrator`.

### State contains secrets

The generated Postgres admin password, the Entra client secret and any
`app_secrets` are written to Key Vault **and are also stored in Terraform
state**. Use a remote backend with encryption at rest and tight access control
(for example an Azure Storage backend with Entra auth and no shared keys).
See [ADR-0004](docs/decisions/0004-key-vault-references-and-generated-secrets.md).

## Runtime contract

The module gives the Backstage container everything a standard backend needs.
The app repository depends on these names.

| Env var | Source | Kind |
|---|---|---|
| `POSTGRES_HOST`, `POSTGRES_PORT`, `POSTGRES_USER` | database module | plain |
| `POSTGRES_DB` | database module (`backstage`) | plain |
| `POSTGRES_PASSWORD` | Key Vault secret `postgres-admin-password` | secret reference |
| `AUTH_MICROSOFT_CLIENT_ID`, `AUTH_MICROSOFT_TENANT_ID` | Entra module | plain |
| `AUTH_MICROSOFT_CLIENT_SECRET` | Key Vault secret `entra-client-secret` | secret reference |
| `TECHDOCS_STORAGE_ACCOUNT`, `TECHDOCS_CONTAINER` | storage module | plain |
| `AZURE_CLIENT_ID` | managed identity client ID (for `@azure/identity`) | plain |
| `APP_BASE_URL`, `BACKEND_BASE_URL` | Front Door / custom domain / default ingress FQDN | plain |
| `APPLICATIONINSIGHTS_CONNECTION_STRING` | only with `enable_application_insights` | secret reference |
| anything in `app_env` | caller | plain |
| anything in `app_secrets` | caller, via Key Vault `app-<name>` | secret reference |

- Ingress target port: `7007` (`target_port`).
- Health probes (`health_probes`): liveness and startup
  `/.backstage/health/v1/liveness`, readiness `/.backstage/health/v1/readiness`.
  These are the root health service endpoints in current Backstage releases;
  older apps may need `health_probes.enabled = false` or custom paths.
- Entra redirect URI: `${APP_BASE_URL}/api/auth/microsoft/handler/frame`.
- Secret references are **versionless**, so a rotated secret is picked up when
  a new replica starts (restart the revision to force it).

Role assignments for the app identity:

| Role | Scope |
|---|---|
| `AcrPull` | the registry |
| `Key Vault Secrets User` | the Key Vault |
| `Storage Blob Data Contributor` | the TechDocs container only |
| `Reader` | each `resource_graph_reader_scopes` entry |

## Building your Backstage image for this module

1. Scaffold and build the app as usual (`npx @backstage/create-app`, then the
   backend `Dockerfile` that create-app generates).
2. Add `app-config.production.yaml` (below) to the image.
3. Push to the module's registry, e.g.
   `az acr build -r "$(terraform output -raw acr_login_server)" -t backstage:1.0.0 .`
4. Set `container_image` and apply.

```yaml
# app-config.production.yaml
app:
  baseUrl: ${APP_BASE_URL}

backend:
  baseUrl: ${BACKEND_BASE_URL}
  listen:
    port: 7007
  database:
    client: pg
    connection:
      host: ${POSTGRES_HOST}
      port: ${POSTGRES_PORT}
      user: ${POSTGRES_USER}
      password: ${POSTGRES_PASSWORD}
      # Azure Database for PostgreSQL enforces TLS; its CA chain is in Node's
      # default trust store.
      ssl:
        require: true
        rejectUnauthorized: true
    # Default plugin division mode creates one database per plugin; the admin
    # user has CREATEDB. Alternatively use `pluginDivisionMode: schema` with
    # the pre-created `${POSTGRES_DB}` database.

auth:
  environment: production
  providers:
    microsoft:
      production:
        clientId: ${AUTH_MICROSOFT_CLIENT_ID}
        clientSecret: ${AUTH_MICROSOFT_CLIENT_SECRET}
        tenantId: ${AUTH_MICROSOFT_TENANT_ID}
        domainHint: ${AUTH_MICROSOFT_TENANT_ID}
        signIn:
          resolvers:
            - resolver: emailMatchingUserEntityProfileEmail

techdocs:
  builder: local
  generator:
    runIn: local
  publisher:
    type: azureBlobStorage
    azureBlobStorage:
      containerName: ${TECHDOCS_CONTAINER}
      credentials:
        # No key: DefaultAzureCredential uses the managed identity via AZURE_CLIENT_ID.
        accountName: ${TECHDOCS_STORAGE_ACCOUNT}

# Optional, with enable_msgraph_ingestion = true (after admin consent):
catalog:
  providers:
    microsoftGraphOrg:
      default:
        tenantId: ${AUTH_MICROSOFT_TENANT_ID}
        clientId: ${AUTH_MICROSOFT_CLIENT_ID}
        clientSecret: ${AUTH_MICROSOFT_CLIENT_SECRET}
        schedule:
          frequency: PT1H
          timeout: PT50M
```

Azure APIs called from Backstage plugins (Resource Graph, Blob Storage, and so
on) should use `DefaultAzureCredential` from `@azure/identity`. It picks up the
user-assigned identity from `AZURE_CLIENT_ID`. Grant read access with
`resource_graph_reader_scopes`.

## Entra SSO

With `enable_entra_sso = true` (default) the module creates a single-tenant
app registration with the delegated Microsoft Graph scopes `openid`,
`profile`, `email`, `offline_access` and `User.Read`, plus a service principal
and a client secret stored in Key Vault. The secret rotates on the first apply
after 180 days; the old one stays valid for 30 more days.

`enable_msgraph_ingestion = true` adds the application permissions
`User.Read.All` and `GroupMember.Read.All` for the msgraph catalog provider.
**Admin consent is a manual step** (Entra portal → App registrations →
API permissions → Grant admin consent) unless `entra_grant_admin_consent =
true` and the deployer holds `Privileged Role Administrator`.

## Custom domains

Without Front Door, `custom_domain` binds a hostname directly to the Container
App:

1. Create DNS records, using the outputs from a first apply without
   `custom_domain`:
   - `CNAME <hostname>` → `container_app_default_fqdn`
   - `TXT asuid.<hostname>` → `custom_domain_verification_id`
2. Set `custom_domain = { hostname = "backstage.example.com" }` and apply. The
   hostname is added and a free managed certificate is requested.
3. Bind the certificate once it is issued (azurerm cannot do this in the same
   apply):
   `az containerapp hostname bind -g <rg> -n <app> --hostname <hostname> --environment <env> --validation-method CNAME`.
   Terraform ignores the binding afterwards.

To bring your own certificate, upload it as a Container Apps environment
certificate and pass `certificate_id`; the binding is then fully managed.

`APP_BASE_URL`, `BACKEND_BASE_URL` and the Entra redirect URI switch to the
custom hostname.

## Front Door

`enable_front_door = true` (requires `network_mode = "private"`) adds Azure
Front Door Premium with a WAF policy in **Prevention** mode (Microsoft Default
Rule Set 2.1 and Bot Manager 1.1). Its origin reaches the internal Container
Apps environment over **Private Link**, so the app has no public ingress of
its own. `APP_BASE_URL`, `BACKEND_BASE_URL` and the Entra redirect URI use the
Front Door hostname, or `custom_domain` when set.

After the first apply, **approve the Private Link connection** that Front
Door requested on the Container Apps environment. Until then Front Door
returns errors:

```sh
az network private-endpoint-connection list --id "$(terraform output -raw container_app_environment_id)" \
  --query "[?properties.privateLinkServiceConnectionState.status=='Pending'].id" -o tsv |
  xargs -r -n1 az network private-endpoint-connection approve --description "Front Door" --id
```

With `custom_domain`, Front Door issues a managed certificate. Create:

- `CNAME <hostname>` → `front_door_endpoint_host_name`
- `TXT _dnsauth.<hostname>` → `front_door_custom_domain_validation_token`

`custom_domain.certificate_id` is ignored when Front Door is enabled.

## Hardening

- **Diagnostics** (`enable_diagnostic_settings`, default on): logs and metrics
  from every supporting resource go to the module's Log Analytics workspace.
- **Locks** (`enable_resource_locks`, default off): `CanNotDelete` on Postgres,
  Key Vault, storage and ACR. Turn them off and apply before destroying.
- **Postgres**: `postgres_high_availability` (zone-redundant; `standard` tier
  only) and `postgres_backup_retention_days` (7-35).
- **Key Vault** purge protection is on for the `standard` tier.

See [UPGRADING.md](UPGRADING.md) for changes that replace resources.

## Development

```sh
terraform fmt -recursive
terraform init -backend=false && terraform validate
terraform test -test-directory=tests/unit   # no Azure access needed
tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"
checkov -d . --config-file .checkov.yaml
terraform-docs -c .terraform-docs.yml .
```

CI runs all of the above on Terraform and OpenTofu (`.github/workflows/pr.yml`).
`e2e.yml` (manual) deploys `examples/minimal` into a real subscription over
OIDC, runs `tests/e2e` and destroys it.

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
| <a name="module_edge"></a> [edge](#module\_edge) | ./modules/edge | n/a |
| <a name="module_entra"></a> [entra](#module\_entra) | ./modules/entra | n/a |
| <a name="module_identity"></a> [identity](#module\_identity) | ./modules/identity | n/a |
| <a name="module_network"></a> [network](#module\_network) | ./modules/network | n/a |
| <a name="module_observability"></a> [observability](#module\_observability) | ./modules/observability | n/a |
| <a name="module_registry"></a> [registry](#module\_registry) | ./modules/registry | n/a |
| <a name="module_secrets"></a> [secrets](#module\_secrets) | ./modules/secrets | n/a |
| <a name="module_storage"></a> [storage](#module\_storage) | ./modules/storage | n/a |

### Resources

| Name | Type |
|------|------|
| [azurerm_management_lock.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/management_lock) | resource |
| [azurerm_monitor_diagnostic_setting.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |
| [azurerm_resource_group.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [random_string.suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |
| [azurerm_resource_group.existing](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resource_group) | data source |

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Short workload prefix used in every resource name, e.g. `bstg`. 2-10 lowercase alphanumerics, starting with a letter. | `string` | n/a | yes |
| <a name="input_allowed_ip_ranges"></a> [allowed\_ip\_ranges](#input\_allowed\_ip\_ranges) | Public mode: CIDR ranges allowed to reach the Backstage ingress. Empty allows the internet. | `list(string)` | `[]` | no |
| <a name="input_app_env"></a> [app\_env](#input\_app\_env) | Extra non-secret environment variables for the Backstage container. Cannot override the module's runtime contract variables. | `map(string)` | `{}` | no |
| <a name="input_app_secrets"></a> [app\_secrets](#input\_app\_secrets) | Extra secret environment variables, e.g. `{ GITHUB_TOKEN = "..." }`. Each is stored in Key Vault as `app-<name>` and referenced by the container; values are also in Terraform state. | `map(string)` | `{}` | no |
| <a name="input_container_image"></a> [container\_image](#input\_container\_image) | Full Backstage container image reference including tag or digest, e.g. `crexample.azurecr.io/backstage:1.2.3`. Defaults to the Container Apps hello-world image (which listens on port 80; set target\_port and health\_probes accordingly). | `string` | `"mcr.microsoft.com/k8se/quickstart:latest"` | no |
| <a name="input_custom_domain"></a> [custom\_domain](#input\_custom\_domain) | Custom hostname for Backstage, e.g. `backstage.example.com`. `certificate_id` is an existing Container Apps environment certificate; when null a free managed certificate is requested (see README "Custom domains"). | <pre>object({<br/>    hostname       = string<br/>    certificate_id = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_deployer_ip_ranges"></a> [deployer\_ip\_ranges](#input\_deployer\_ip\_ranges) | Private mode only: public IP ranges of the machine running Terraform, allowed through the Key Vault firewall so it can write secrets. Leave empty when Terraform runs inside (or peered to) the VNet. | `list(string)` | `[]` | no |
| <a name="input_enable_application_insights"></a> [enable\_application\_insights](#input\_enable\_application\_insights) | Create a workspace-based Application Insights component and pass its connection string to the app as `APPLICATIONINSIGHTS_CONNECTION_STRING`. | `bool` | `false` | no |
| <a name="input_enable_diagnostic_settings"></a> [enable\_diagnostic\_settings](#input\_enable\_diagnostic\_settings) | Send resource logs and metrics to the module's Log Analytics workspace from every resource that supports diagnostic settings. | `bool` | `true` | no |
| <a name="input_enable_entra_sso"></a> [enable\_entra\_sso](#input\_enable\_entra\_sso) | Create an Entra ID app registration for the Backstage Microsoft auth provider and pass its credentials to the app. | `bool` | `true` | no |
| <a name="input_enable_front_door"></a> [enable\_front\_door](#input\_enable\_front\_door) | Put Azure Front Door Premium with a WAF policy (Prevention mode) in front of the app, reaching the internal Container Apps environment over Private Link. Requires network\_mode = "private". custom\_domain is then served by Front Door. | `bool` | `false` | no |
| <a name="input_enable_msgraph_ingestion"></a> [enable\_msgraph\_ingestion](#input\_enable\_msgraph\_ingestion) | Add Microsoft Graph application permissions (User.Read.All, GroupMember.Read.All) for the msgraph catalog provider. Needs admin consent. | `bool` | `false` | no |
| <a name="input_enable_resource_locks"></a> [enable\_resource\_locks](#input\_enable\_resource\_locks) | Add CanNotDelete management locks to the resources that hold data or identity (Postgres, Key Vault, storage, registry). Remove the locks (set false and apply) before destroying. | `bool` | `false` | no |
| <a name="input_entra_grant_admin_consent"></a> [entra\_grant\_admin\_consent](#input\_entra\_grant\_admin\_consent) | Grant admin consent for the Graph permissions from Terraform. The deploying identity then needs Privileged Role Administrator; leave false to consent manually in the Entra portal. | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource names and tags, e.g. `dev`, `prod`. 1-8 lowercase alphanumerics. | `string` | `"dev"` | no |
| <a name="input_health_probes"></a> [health\_probes](#input\_health\_probes) | Container health probes. Paths default to Backstage's root health service endpoints. | <pre>object({<br/>    enabled               = optional(bool, true)<br/>    liveness_path         = optional(string, "/.backstage/health/v1/liveness")<br/>    readiness_path        = optional(string, "/.backstage/health/v1/readiness")<br/>    initial_delay_seconds = optional(number, 10)<br/>  })</pre> | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for all resources. | `string` | `"uksouth"` | no |
| <a name="input_network_mode"></a> [network\_mode](#input\_network\_mode) | `public`: public endpoints with RBAC and optional IP allow-lists (demo/dev). `private`: VNet, internal Container Apps environment, VNet-integrated Postgres and private endpoints for Key Vault, storage and ACR (enterprise). | `string` | `"public"` | no |
| <a name="input_postgres_backup_retention_days"></a> [postgres\_backup\_retention\_days](#input\_postgres\_backup\_retention\_days) | PostgreSQL point-in-time-restore backup retention in days (7-35). | `number` | `7` | no |
| <a name="input_postgres_high_availability"></a> [postgres\_high\_availability](#input\_postgres\_high\_availability) | Enable zone-redundant high availability for PostgreSQL (standby in another zone). Requires sku\_tier = "standard"; Burstable SKUs do not support HA. | `bool` | `false` | no |
| <a name="input_resource_graph_reader_scopes"></a> [resource\_graph\_reader\_scopes](#input\_resource\_graph\_reader\_scopes) | Subscription (`/subscriptions/<id>`) or management group (`/providers/Microsoft.Management/managementGroups/<id>`) IDs on which the Backstage identity gets Reader, for Azure Resource Graph ingestion. | `list(string)` | `[]` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Existing resource group to deploy into. When null, the module creates `rg-<prefix>-<environment>`. | `string` | `null` | no |
| <a name="input_sku_tier"></a> [sku\_tier](#input\_sku\_tier) | Size of the platform: `small` (dev/demo) or `standard` (production). Maps to Postgres, Container Apps, ACR and storage SKUs in locals.tf. | `string` | `"small"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags added to every taggable resource. The module always adds `managed-by`, `module` and `environment`. | `map(string)` | `{}` | no |
| <a name="input_target_port"></a> [target\_port](#input\_target\_port) | Port the container listens on. Backstage's backend listens on 7007. | `number` | `7007` | no |
| <a name="input_vnet_address_space"></a> [vnet\_address\_space](#input\_vnet\_address\_space) | Private mode only: VNet address space. Subnets are carved from the first entry, which must be /22 or larger. | `list(string)` | <pre>[<br/>  "10.60.0.0/16"<br/>]</pre> | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_acr_login_server"></a> [acr\_login\_server](#output\_acr\_login\_server) | Login server of the container registry to push the Backstage image to. |
| <a name="output_backstage_url"></a> [backstage\_url](#output\_backstage\_url) | Base URL Backstage is served from. |
| <a name="output_container_app_default_fqdn"></a> [container\_app\_default\_fqdn](#output\_container\_app\_default\_fqdn) | Default FQDN of the Container App; point a custom domain CNAME here. |
| <a name="output_container_app_environment_id"></a> [container\_app\_environment\_id](#output\_container\_app\_environment\_id) | Resource ID of the Container Apps environment. |
| <a name="output_container_app_name"></a> [container\_app\_name](#output\_container\_app\_name) | Name of the Backstage Container App. |
| <a name="output_custom_domain_verification_id"></a> [custom\_domain\_verification\_id](#output\_custom\_domain\_verification\_id) | Value for the `asuid.<hostname>` TXT record required before binding custom\_domain. |
| <a name="output_entra_client_id"></a> [entra\_client\_id](#output\_entra\_client\_id) | Client ID of the Backstage Entra app registration, or null when SSO is disabled. |
| <a name="output_entra_redirect_uri"></a> [entra\_redirect\_uri](#output\_entra\_redirect\_uri) | Redirect URI registered for the Backstage Microsoft auth provider, or null when SSO is disabled. |
| <a name="output_entra_tenant_id"></a> [entra\_tenant\_id](#output\_entra\_tenant\_id) | Tenant ID of the Backstage Entra app registration, or null when SSO is disabled. |
| <a name="output_front_door_custom_domain_validation_token"></a> [front\_door\_custom\_domain\_validation\_token](#output\_front\_door\_custom\_domain\_validation\_token) | Value for the `_dnsauth.<hostname>` TXT record that validates custom\_domain on Front Door, or null. |
| <a name="output_front_door_endpoint_host_name"></a> [front\_door\_endpoint\_host\_name](#output\_front\_door\_endpoint\_host\_name) | Front Door endpoint hostname (*.azurefd.net), or null when Front Door is disabled. Point a custom domain CNAME here. |
| <a name="output_key_vault_uri"></a> [key\_vault\_uri](#output\_key\_vault\_uri) | URI of the Key Vault holding Backstage secrets. |
| <a name="output_log_analytics_workspace_id"></a> [log\_analytics\_workspace\_id](#output\_log\_analytics\_workspace\_id) | Resource ID of the Log Analytics workspace receiving logs and metrics. |
| <a name="output_managed_identity_client_id"></a> [managed\_identity\_client\_id](#output\_managed\_identity\_client\_id) | Client ID of the Backstage user-assigned managed identity (set as AZURE\_CLIENT\_ID in the app). |
| <a name="output_managed_identity_principal_id"></a> [managed\_identity\_principal\_id](#output\_managed\_identity\_principal\_id) | Principal ID of the Backstage managed identity, for granting further roles. |
| <a name="output_postgres_fqdn"></a> [postgres\_fqdn](#output\_postgres\_fqdn) | FQDN of the PostgreSQL Flexible Server. |
| <a name="output_private_endpoints_subnet_id"></a> [private\_endpoints\_subnet\_id](#output\_private\_endpoints\_subnet\_id) | Private-endpoint subnet (private mode), or null. Useful for jump boxes or extra endpoints. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Resource group containing the platform. |
| <a name="output_techdocs_container"></a> [techdocs\_container](#output\_techdocs\_container) | Name of the TechDocs blob container. |
| <a name="output_techdocs_storage_account"></a> [techdocs\_storage\_account](#output\_techdocs\_storage\_account) | Name of the TechDocs storage account. |
| <a name="output_virtual_network_id"></a> [virtual\_network\_id](#output\_virtual\_network\_id) | Resource ID of the VNet (private mode), or null. |
<!-- END_TF_DOCS -->
