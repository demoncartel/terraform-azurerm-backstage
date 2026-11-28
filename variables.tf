# -----------------------------------------------------------------------------
# General
# -----------------------------------------------------------------------------

variable "name_prefix" {
  description = "Short workload prefix used in every resource name, e.g. `bstg`. 2-10 lowercase alphanumerics, starting with a letter."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,9}$", var.name_prefix))
    error_message = "name_prefix must be 2-10 lowercase alphanumeric characters and start with a letter."
  }
}

variable "environment" {
  description = "Environment name used in resource names and tags, e.g. `dev`, `prod`. 1-8 lowercase alphanumerics."
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[a-z0-9]{1,8}$", var.environment))
    error_message = "environment must be 1-8 lowercase alphanumeric characters."
  }
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "uksouth"
}

variable "resource_group_name" {
  description = "Existing resource group to deploy into. When null, the module creates `rg-<prefix>-<environment>`."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags added to every taggable resource. The module always adds `managed-by`, `module` and `environment`."
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Sizing and network
# -----------------------------------------------------------------------------

variable "sku_tier" {
  description = "Size of the platform: `small` (dev/demo) or `standard` (production). Maps to Postgres, Container Apps, ACR and storage SKUs in locals.tf."
  type        = string
  default     = "small"

  validation {
    condition     = contains(["small", "standard"], var.sku_tier)
    error_message = "sku_tier must be small or standard."
  }
}

variable "network_mode" {
  description = "`public`: public endpoints with RBAC and optional IP allow-lists (demo/dev). `private`: VNet, internal Container Apps environment, VNet-integrated Postgres and private endpoints for Key Vault, storage and ACR (enterprise)."
  type        = string
  default     = "public"

  validation {
    condition     = contains(["public", "private"], var.network_mode)
    error_message = "network_mode must be public or private."
  }
}

variable "vnet_address_space" {
  description = "Private mode only: VNet address space. Subnets are carved from the first entry, which must be /22 or larger."
  type        = list(string)
  default     = ["10.60.0.0/16"]

  validation {
    condition     = length(var.vnet_address_space) > 0 && can(cidrhost(var.vnet_address_space[0], 0)) && try(tonumber(split("/", var.vnet_address_space[0])[1]) <= 22, false)
    error_message = "vnet_address_space[0] must be a CIDR of /22 or larger."
  }
}

variable "deployer_ip_ranges" {
  description = "Private mode only: public IP ranges of the machine running Terraform, allowed through the Key Vault firewall so it can write secrets. Leave empty when Terraform runs inside (or peered to) the VNet."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.deployer_ip_ranges : can(cidrhost(c, 0))])
    error_message = "Every deployer_ip_ranges entry must be a CIDR."
  }
}

variable "allowed_ip_ranges" {
  description = "Public mode: CIDR ranges allowed to reach the Backstage ingress. Empty allows the internet."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_ip_ranges : can(cidrhost(c, 0))])
    error_message = "Every allowed_ip_ranges entry must be a CIDR, e.g. 203.0.113.10/32."
  }
}

variable "enable_front_door" {
  description = "Put Azure Front Door Premium with a WAF policy (Prevention mode) in front of the app, reaching the internal Container Apps environment over Private Link. Requires network_mode = \"private\". custom_domain is then served by Front Door."
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_front_door || var.network_mode == "private"
    error_message = "enable_front_door requires network_mode = \"private\"."
  }
}

variable "custom_domain" {
  description = "Custom hostname for Backstage, e.g. `backstage.example.com`. `certificate_id` is an existing Container Apps environment certificate; when null a free managed certificate is requested (see README \"Custom domains\")."
  type = object({
    hostname       = string
    certificate_id = optional(string)
  })
  default = null

  validation {
    condition     = var.custom_domain == null || can(regex("^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z]{2,}$", var.custom_domain.hostname))
    error_message = "custom_domain.hostname must be a lowercase fully qualified hostname without scheme or path."
  }
}

# -----------------------------------------------------------------------------
# Backstage container
# -----------------------------------------------------------------------------

variable "container_image" {
  description = "Full Backstage container image reference including tag or digest, e.g. `crexample.azurecr.io/backstage:1.2.3`. Defaults to the Container Apps hello-world image (which listens on port 80; set target_port and health_probes accordingly)."
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "target_port" {
  description = "Port the container listens on. Backstage's backend listens on 7007."
  type        = number
  default     = 7007
}

variable "health_probes" {
  description = "Container health probes. Paths default to Backstage's root health service endpoints."
  type = object({
    enabled               = optional(bool, true)
    liveness_path         = optional(string, "/.backstage/health/v1/liveness")
    readiness_path        = optional(string, "/.backstage/health/v1/readiness")
    initial_delay_seconds = optional(number, 10)
  })
  default = {}
}

variable "app_env" {
  description = "Extra non-secret environment variables for the Backstage container. Cannot override the module's runtime contract variables."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k in keys(var.app_env) : can(regex("^[A-Za-z_][A-Za-z0-9_]*$", k))])
    error_message = "app_env keys must be valid environment variable names."
  }

  validation {
    condition = length(setintersection(keys(var.app_env), [
      "POSTGRES_HOST", "POSTGRES_PORT", "POSTGRES_USER", "POSTGRES_PASSWORD", "POSTGRES_DB",
      "AUTH_MICROSOFT_CLIENT_ID", "AUTH_MICROSOFT_TENANT_ID", "AUTH_MICROSOFT_CLIENT_SECRET",
      "TECHDOCS_STORAGE_ACCOUNT", "TECHDOCS_CONTAINER", "AZURE_CLIENT_ID",
      "APP_BASE_URL", "BACKEND_BASE_URL", "APPLICATIONINSIGHTS_CONNECTION_STRING",
    ])) == 0
    error_message = "app_env cannot override variables set by the module (see README \"Runtime contract\")."
  }
}

variable "app_secrets" {
  description = "Extra secret environment variables, e.g. `{ GITHUB_TOKEN = \"...\" }`. Each is stored in Key Vault as `app-<name>` and referenced by the container; values are also in Terraform state."
  type        = map(string)
  default     = {}
  sensitive   = true

  validation {
    condition     = alltrue([for k in keys(var.app_secrets) : can(regex("^[A-Z_][A-Z0-9_]*$", k))])
    error_message = "app_secrets keys must be UPPER_SNAKE_CASE environment variable names."
  }
}

# -----------------------------------------------------------------------------
# Identity and access
# -----------------------------------------------------------------------------

variable "enable_entra_sso" {
  description = "Create an Entra ID app registration for the Backstage Microsoft auth provider and pass its credentials to the app."
  type        = bool
  default     = true
}

variable "enable_msgraph_ingestion" {
  description = "Add Microsoft Graph application permissions (User.Read.All, GroupMember.Read.All) for the msgraph catalog provider. Needs admin consent."
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_msgraph_ingestion || var.enable_entra_sso
    error_message = "enable_msgraph_ingestion requires enable_entra_sso = true."
  }
}

variable "entra_grant_admin_consent" {
  description = "Grant admin consent for the Graph permissions from Terraform. The deploying identity then needs Privileged Role Administrator; leave false to consent manually in the Entra portal."
  type        = bool
  default     = false
}

variable "resource_graph_reader_scopes" {
  description = "Subscription (`/subscriptions/<id>`) or management group (`/providers/Microsoft.Management/managementGroups/<id>`) IDs on which the Backstage identity gets Reader, for Azure Resource Graph ingestion."
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Data and operations
# -----------------------------------------------------------------------------

variable "postgres_high_availability" {
  description = "Enable zone-redundant high availability for PostgreSQL (standby in another zone). Requires sku_tier = \"standard\"; Burstable SKUs do not support HA."
  type        = bool
  default     = false

  validation {
    condition     = !var.postgres_high_availability || var.sku_tier == "standard"
    error_message = "postgres_high_availability requires sku_tier = \"standard\"."
  }
}

variable "postgres_backup_retention_days" {
  description = "PostgreSQL point-in-time-restore backup retention in days (7-35)."
  type        = number
  default     = 7

  validation {
    condition     = var.postgres_backup_retention_days >= 7 && var.postgres_backup_retention_days <= 35
    error_message = "postgres_backup_retention_days must be between 7 and 35."
  }
}

variable "enable_application_insights" {
  description = "Create a workspace-based Application Insights component and pass its connection string to the app as `APPLICATIONINSIGHTS_CONNECTION_STRING`."
  type        = bool
  default     = false
}

variable "enable_diagnostic_settings" {
  description = "Send resource logs and metrics to the module's Log Analytics workspace from every resource that supports diagnostic settings."
  type        = bool
  default     = true
}

variable "enable_resource_locks" {
  description = "Add CanNotDelete management locks to the resources that hold data or identity (Postgres, Key Vault, storage, registry). Remove the locks (set false and apply) before destroying."
  type        = bool
  default     = false
}
