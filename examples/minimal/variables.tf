variable "name_prefix" {
  description = "Short prefix for resource names."
  type        = string
  default     = "bstg"
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "uksouth"
}
