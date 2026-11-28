variable "environment_name" {
  description = "Name of the Container Apps environment."
  type        = string
}

variable "app_name" {
  description = "Name of the Container App (max 32 characters, lowercase alphanumerics and '-')."
  type        = string
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to deploy into."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace that receives environment logs."
  type        = string
}

variable "infrastructure_subnet_id" {
  description = "Subnet delegated to Microsoft.App/environments. Null for a Microsoft-managed network (public mode)."
  type        = string
  default     = null
}

variable "internal_load_balancer_enabled" {
  description = "Make the environment internal-only. Only used with infrastructure_subnet_id."
  type        = bool
  default     = false
}

variable "zone_redundancy_enabled" {
  description = "Spread the environment across availability zones. Only used with infrastructure_subnet_id."
  type        = bool
  default     = false
}

variable "identity_id" {
  description = "User-assigned managed identity attached to the app; used for image pull and Key Vault references."
  type        = string
}

variable "registry_server" {
  description = "Login server of the container registry the identity can pull from."
  type        = string
}

variable "container_image" {
  description = "Full container image reference including tag or digest."
  type        = string
}

variable "target_port" {
  description = "Port the container listens on."
  type        = number
  default     = 7007
}

variable "cpu" {
  description = "vCPU per replica."
  type        = number
}

variable "memory" {
  description = "Memory per replica, e.g. 1Gi. Must be a valid pair with cpu for the Consumption profile."
  type        = string
}

variable "min_replicas" {
  description = "Minimum replica count."
  type        = number
}

variable "max_replicas" {
  description = "Maximum replica count."
  type        = number
}

variable "env" {
  description = "Plain (non-secret) environment variables. APP_BASE_URL and BACKEND_BASE_URL are added by this module."
  type        = map(string)
  default     = {}
}

variable "secret_env" {
  description = "Environment variables sourced from Key Vault: env var name => versionless Key Vault secret ID."
  type        = map(string)
  default     = {}
}

variable "allowed_ip_ranges" {
  description = "CIDR ranges allowed to reach ingress. Empty allows all."
  type        = list(string)
  default     = []
}

variable "base_url_override" {
  description = "Public base URL (scheme + host, no trailing slash) when the app is served from a custom domain or Front Door."
  type        = string
  default     = null
}

variable "health_probes" {
  description = "HTTP health probe settings."
  type = object({
    enabled               = bool
    liveness_path         = string
    readiness_path        = string
    initial_delay_seconds = number
  })
}

variable "wait_for" {
  description = "Any value that must be known before the app is created (e.g. the identity module's role_assignments_ready output)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}

variable "custom_domain" {
  description = "Custom hostname bound directly to the Container App. certificate_id is an existing Container Apps environment certificate; when null a managed certificate is requested."
  type = object({
    hostname       = string
    certificate_id = optional(string)
  })
  default = null
}

variable "private_dns_enabled" {
  description = "Create a private DNS zone for the environment's default domain, linked to private_dns_vnet_id. Use with internal environments."
  type        = bool
  default     = false
}

variable "private_dns_vnet_id" {
  description = "VNet to link the environment's private DNS zone to. Required when private_dns_enabled is true."
  type        = string
  default     = null
}
