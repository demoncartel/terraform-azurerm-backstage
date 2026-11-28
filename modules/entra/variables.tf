variable "display_name" {
  description = "Display name of the app registration."
  type        = string
}

variable "base_url" {
  description = "Backstage base URL, used as the homepage URL."
  type        = string
}

variable "redirect_uri" {
  description = "OAuth redirect URI for the Backstage Microsoft auth provider."
  type        = string
}

variable "owners" {
  description = "Additional owner object IDs. The deploying identity is always an owner."
  type        = list(string)
  default     = []
}

variable "enable_msgraph_ingestion" {
  description = "Add Microsoft Graph application permissions User.Read.All and GroupMember.Read.All for the Backstage msgraph catalog provider."
  type        = bool
  default     = false
}

variable "grant_admin_consent" {
  description = "Grant admin consent for the requested Graph permissions from Terraform. Requires a privileged deployer."
  type        = bool
  default     = false
}

variable "client_secret_rotation_days" {
  description = "Rotate the client secret on the first apply after this many days."
  type        = number
  default     = 180
}

variable "client_secret_grace_days" {
  description = "Days the current client secret stays valid after its rotation date."
  type        = number
  default     = 30
}
