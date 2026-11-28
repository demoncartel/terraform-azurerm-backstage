variable "profile_name" {
  description = "Name of the Front Door profile."
  type        = string
}

variable "endpoint_name" {
  description = "Name of the Front Door endpoint (becomes part of its *.azurefd.net hostname)."
  type        = string
}

variable "waf_policy_name" {
  description = "Name of the WAF policy (alphanumerics only)."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9]{0,127}$", var.waf_policy_name))
    error_message = "waf_policy_name must start with a letter and contain only alphanumerics."
  }
}

variable "resource_group_name" {
  description = "Resource group to deploy into."
  type        = string
}

variable "location" {
  description = "Region of the Container Apps environment (for the Private Link origin)."
  type        = string
}

variable "container_app_environment_id" {
  description = "Internal Container Apps environment reached over Private Link."
  type        = string
}

variable "origin_host_name" {
  description = "Default FQDN of the Container App."
  type        = string
}

variable "health_probe_path" {
  description = "Path Front Door probes on the origin."
  type        = string
  default     = "/"
}

variable "custom_domain_hostname" {
  description = "Custom hostname served by Front Door with a managed certificate. Null for the azurefd.net hostname only."
  type        = string
  default     = null
}

variable "waf_mode" {
  description = "WAF mode."
  type        = string
  default     = "Prevention"

  validation {
    condition     = contains(["Prevention", "Detection"], var.waf_mode)
    error_message = "waf_mode must be Prevention or Detection."
  }
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
