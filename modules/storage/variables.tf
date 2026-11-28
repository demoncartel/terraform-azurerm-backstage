variable "name" {
  description = "Globally unique storage account name (3-24 lowercase alphanumeric characters)."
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

variable "replication_type" {
  description = "Storage replication type."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "GZRS"], var.replication_type)
    error_message = "replication_type must be LRS, ZRS, GRS or GZRS."
  }
}

variable "container_name" {
  description = "Name of the blob container that holds TechDocs sites."
  type        = string
  default     = "techdocs"
}

variable "soft_delete_retention_days" {
  description = "Blob and container soft-delete retention in days."
  type        = number
  default     = 7
}

variable "public_network_access_enabled" {
  description = "Allow access over the public endpoint."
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
