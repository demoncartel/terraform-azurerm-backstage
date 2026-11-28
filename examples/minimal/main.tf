# Smallest working deployment: public networking, smallest SKUs and the
# Container Apps hello-world image in place of Backstage.

provider "azurerm" {
  features {
    key_vault {
      # Soft-deleted vaults would otherwise linger after destroy.
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = false
    }
  }

  # The TechDocs storage account has shared keys disabled.
  storage_use_azuread = true
}

provider "azuread" {}

module "backstage" {
  source = "../.."

  name_prefix = var.name_prefix
  environment = "dev"
  location    = var.location
  sku_tier    = "small"

  # Placeholder image: listens on port 80 and has no Backstage health endpoints.
  container_image = "mcr.microsoft.com/k8se/quickstart:latest"
  target_port     = 80
  health_probes = {
    liveness_path  = "/"
    readiness_path = "/"
  }

  tags = {
    example = "minimal"
  }
}
