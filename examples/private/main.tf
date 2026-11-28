# Enterprise shape: everything on a VNet with no public data-plane endpoints.
# The app is reachable only from inside the VNet (or anything peered to it):
# use a jump box / Bastion, a peered hub network, or Front Door Premium with a
# private link origin (enable_front_door).

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = false
    }
  }
  storage_use_azuread = true
}

provider "azuread" {}

module "backstage" {
  source = "../.."

  name_prefix  = var.name_prefix
  environment  = "dev"
  location     = var.location
  sku_tier     = "small"
  network_mode = "private"

  vnet_address_space = ["10.60.0.0/16"]

  # Option 2 for reaching the app: Front Door Premium + WAF over Private Link.
  enable_front_door = var.enable_front_door

  # Terraform writes secrets to Key Vault. If it runs outside the VNet (e.g. a
  # GitHub-hosted runner), list its egress IP here; otherwise leave empty.
  deployer_ip_ranges = var.deployer_ip_ranges

  container_image = "mcr.microsoft.com/k8se/quickstart:latest"
  target_port     = 80
  health_probes = {
    liveness_path  = "/"
    readiness_path = "/"
  }

  tags = {
    example = "private"
  }
}
