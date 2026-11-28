variable "name" {
  description = "Globally unique Key Vault name (3-24 characters)."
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

variable "tenant_id" {
  description = "Entra tenant ID that owns the Key Vault."
  type        = string
}

variable "sku_name" {
  description = "Key Vault SKU."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "sku_name must be standard or premium."
  }
}

variable "purge_protection_enabled" {
  description = "Enable purge protection. Once enabled it cannot be disabled, and a destroyed vault stays soft-deleted for the retention period."
  type        = bool
  default     = false
}

variable "soft_delete_retention_days" {
  description = "Soft-delete retention period in days (7-90)."
  type        = number
  default     = 7
}

variable "public_network_access_enabled" {
  description = "Allow access to the vault over its public endpoint."
  type        = bool
  default     = true
}

variable "allowed_ip_ranges" {
  description = "IP ranges allowed through the vault firewall. When empty and public access is enabled, the firewall allows all networks (access is still RBAC-controlled)."
  type        = list(string)
  default     = []
}

variable "deployer_object_id" {
  description = "Object ID of the identity running Terraform; granted Key Vault Secrets Officer."
  type        = string
}

variable "rbac_propagation_wait" {
  description = "How long to wait after granting the deployer access before writing secrets."
  type        = string
  default     = "60s"
}

variable "secret_names" {
  description = "Names of the secrets to create. Kept separate from secret_values so that for_each keys are not sensitive."
  type        = list(string)
  default     = []
}

variable "secret_values" {
  description = "Secret values keyed by secret name. Every entry in secret_names must have a value here."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}

variable "private_endpoint" {
  description = "Create a private endpoint in this subnet, registered in this private DNS zone. Null for none."
  type = object({
    subnet_id           = string
    private_dns_zone_id = string
  })
  default = null
}
