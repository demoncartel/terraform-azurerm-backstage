variable "name" {
  description = "Globally unique server name."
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

variable "postgres_version" {
  description = "PostgreSQL major version."
  type        = string
  default     = "16"
}

variable "sku_name" {
  description = "Flexible Server SKU, e.g. B_Standard_B1ms or GP_Standard_D2ds_v5."
  type        = string
}

variable "storage_mb" {
  description = "Storage size in MB."
  type        = number
  default     = 32768
}

variable "administrator_login" {
  description = "Administrator login name."
  type        = string
  default     = "backstageadmin"
}

variable "backup_retention_days" {
  description = "Backup retention in days (7-35)."
  type        = number
  default     = 7
}

variable "database_name" {
  description = "Name of the database to create for Backstage."
  type        = string
  default     = "backstage"
}

variable "public_network_access_enabled" {
  description = "Allow access over the public endpoint."
  type        = bool
  default     = true
}

variable "allow_azure_services" {
  description = "In public mode, add the firewall rule that allows connections from Azure services."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}

variable "vnet_integration_enabled" {
  description = "Integrate the server into delegated_subnet_id with private DNS, disabling its public endpoint."
  type        = bool
  default     = false
}

variable "delegated_subnet_id" {
  description = "Subnet delegated to Microsoft.DBforPostgreSQL/flexibleServers for VNet integration. Used when vnet_integration_enabled is true."
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "Private DNS zone (ending in .postgres.database.azure.com) linked to the VNet. Used when vnet_integration_enabled is true."
  type        = string
  default     = null

}

variable "high_availability_enabled" {
  description = "Enable zone-redundant high availability. Not supported on Burstable SKUs."
  type        = bool
  default     = false
}
