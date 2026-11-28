variable "name_prefix" {
  description = "Short prefix for resource names."
  type        = string
  default     = "bstgp"
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "uksouth"
}

variable "deployer_ip_ranges" {
  description = "Egress IP ranges of the machine running Terraform, when it is outside the VNet."
  type        = list(string)
  default     = []
}
