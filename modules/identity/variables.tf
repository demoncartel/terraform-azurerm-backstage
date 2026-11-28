variable "name" {
  description = "Name of the user-assigned managed identity."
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

variable "acr_id" {
  description = "Container registry ID; the identity gets AcrPull."
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault ID; the identity gets Key Vault Secrets User."
  type        = string
}

variable "techdocs_container_id" {
  description = "Resource Manager ID of the TechDocs blob container; the identity gets Storage Blob Data Contributor."
  type        = string
}

variable "resource_graph_reader_scopes" {
  description = "Subscription or management group IDs on which the identity gets Reader."
  type        = list(string)
  default     = []
}

variable "rbac_propagation_wait" {
  description = "How long to wait after creating role assignments."
  type        = string
  default     = "60s"
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
