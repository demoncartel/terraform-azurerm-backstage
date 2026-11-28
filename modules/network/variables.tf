variable "name" {
  description = "Name of the virtual network."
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

variable "address_space" {
  description = "VNet address space. Subnets are carved from the first entry, which must be /22 or larger."
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0 && can(cidrhost(var.address_space[0], 0)) && tonumber(split("/", var.address_space[0])[1]) <= 22
    error_message = "address_space[0] must be a CIDR of /22 or larger."
  }
}

variable "postgres_private_dns_zone_name" {
  description = "Private DNS zone for the VNet-integrated Postgres server; must end in .postgres.database.azure.com."
  type        = string

  validation {
    condition     = endswith(var.postgres_private_dns_zone_name, ".postgres.database.azure.com")
    error_message = "The zone name must end with .postgres.database.azure.com."
  }
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
