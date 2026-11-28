# End-to-end test against real Azure. Run only from .github/workflows/e2e.yml
# (or manually, in a sandbox subscription). terraform test destroys everything
# it created when the run finishes, pass or fail.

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

variables {
  name_prefix = "e2e"
}

run "deploy_minimal" {
  command = apply

  module {
    source = "./examples/minimal"
  }

  assert {
    condition     = startswith(output.backstage_url, "https://")
    error_message = "backstage_url should be an https URL."
  }
}

run "url_returns_200" {
  command = apply

  module {
    source = "./tests/e2e/http-check"
  }

  variables {
    url = run.deploy_minimal.backstage_url
  }

  assert {
    condition     = output.status_code == 200
    error_message = "The deployed app should answer 200."
  }
}
