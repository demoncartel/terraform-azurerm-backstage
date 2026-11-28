variable "name" {
  description = "Globally unique registry name (5-50 alphanumeric characters)."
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

variable "sku" {
  description = "Registry SKU."
  type        = string

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be Basic, Standard or Premium."
  }
}

variable "public_network_access_enabled" {
  description = "Allow access to the registry over its public endpoint."
  type        = bool
  default     = true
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
