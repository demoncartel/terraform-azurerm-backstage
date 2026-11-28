config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "azurerm" {
  enabled = true
  version = "0.33.0"
  source  = "github.com/terraform-linters/tflint-ruleset-azurerm"
}

rule "terraform_documented_variables" {
  enabled = true
}

rule "terraform_documented_outputs" {
  enabled = true
}

rule "terraform_typed_variables" {
  enabled = true
}

rule "terraform_naming_convention" {
  enabled = true
}

# prevent_destroy cannot be driven by a variable, so a reusable module cannot
# set it without making every deployment undeletable. Use the module's
# `enable_resource_locks` input (management locks) instead.
rule "azurerm_resources_missing_prevent_destroy" {
  enabled = false
}
