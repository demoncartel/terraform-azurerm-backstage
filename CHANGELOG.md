# Changelog

All notable changes to this project are documented here. This file is
maintained by [release-please](https://github.com/googleapis/release-please)
from [Conventional Commits](https://www.conventionalcommits.org/); entries in
the "Unreleased" section are written by hand until the first release.

## Unreleased

### Features

- **hardening:** diagnostic settings to Log Analytics on every supporting
  resource, optional `CanNotDelete` locks, Postgres zone-redundant HA and
  backup retention inputs.
- **edge:** optional Front Door Premium (`enable_front_door`) with a WAF
  policy in Prevention mode, a Private Link origin to the internal Container
  Apps environment and a custom domain with a managed certificate.
- **network:** `network_mode = "private"`: VNet with NSG-protected subnets,
  internal Container Apps environment with private DNS, VNet-integrated
  Postgres, and private endpoints for Key Vault, storage and ACR (Premium)
  with public access disabled. `deployer_ip_ranges` lets an outside runner
  write Key Vault secrets. Adds `examples/private`.
- **runtime:** complete Backstage runtime contract, `app_env` and `app_secrets`
  passthrough (secrets via Key Vault references), overridable health probes
  (defaulting to `/.backstage/health/v1/{liveness,readiness}`) and
  `custom_domain` with managed or bring-your-own certificates.
- **tests:** `tests/e2e` deploys `examples/minimal` and checks for HTTP 200.
- **entra:** app registration, service principal and rotating client secret
  (stored in Key Vault) for the Backstage Microsoft auth provider, with
  delegated Graph scopes, optional msgraph ingestion application permissions
  and optional Terraform-granted admin consent.
- **core:** public-mode platform: Log Analytics (+ optional App Insights),
  ACR, Key Vault (RBAC), PostgreSQL Flexible Server with a `backstage`
  database and generated admin password in Key Vault, TechDocs storage,
  user-assigned identity with least-privilege role assignments, Container Apps
  environment and app using managed-identity image pull and Key Vault
  references.
- **examples:** `examples/minimal` with the Container Apps hello-world image.
- **tests:** unit tests (mocked providers) for naming, tags and the SKU map,
  run on Terraform and OpenTofu.
- **scaffold:** repository layout, provider pins, empty submodules, tflint,
  terraform-docs and pre-commit configuration, CI workflows.

### Documentation

- README: runtime contract, "Building your Backstage image for this module"
  with `app-config.production.yaml`, Entra SSO and custom domains.
- ADR-0003 (workload-profiles Consumption environment), ADR-0004 (Key Vault
  references; secrets in state), ADR-0005 (blocking checkov with reasoned
  exceptions), ADR-0006 (app URL derived from the environment domain), ADR-0007 (private
  network shape), ADR-0008 (Front Door Private Link edge), ADR-0009 (diagnostics and
  locks), and an upgrade guide (`UPGRADING.md`).
- ADR-0001 "Record architecture decisions" and ADR-0002 "Plain azurerm
  resources over AVM".
