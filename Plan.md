# Plan: `terraform-azurerm-backstage`

A reusable, opinionated Terraform module that deploys the hosting platform for a Backstage developer portal on Azure. This file is the brief for the agent building the repo. Work through the phases in order, one PR per phase (or smaller).

---

## 1. Goal

Give a client (or us) a working, secure, production-shaped Backstage environment on Azure in a single `terraform apply`, with a small set of switches rather than hundreds of knobs.

**In scope:** the Azure infrastructure and Entra ID configuration Backstage needs to run.

**Out of scope (separate repos):**
- The Backstage app itself (scaffolded with `npx @backstage/create-app`, built into a container image).
- Client-specific deployment roots (a thin root module per client that calls this module with tfvars).

The module takes a container image reference as input. It does not build Backstage.

---

## 2. Constraints and conventions

- **Terraform** `>= 1.9`. Must also pass `tofu validate` / `tofu test` on OpenTofu (CI checks both).
- **Providers:** `azurerm` 4.x, `azuread` 3.x, `random`. Pin them in `versions.tf` with `~>` constraints.
- **Resources:** use plain `azurerm` resources by default, not Azure Verified Modules, so the module stays readable for client teams. Record this choice as ADR-0002 and revisit later.
- **Naming:** a `name_prefix` input plus `random_string` suffix for globally unique names (storage, ACR, Key Vault). Follow the CAF abbreviations (`rg-`, `cae-`, `ca-`, `psql-`, `kv-`, `cr`, `st`, `log-`, `id-`).
- **Tags:** a `tags` input merged with module defaults (`managed-by = terraform`, `module = terraform-azurerm-backstage`) on every taggable resource.
- **No secrets in code.** Generated secrets go into Key Vault. Document that some (Postgres admin password, Entra client secret) will also be in state, so state must be in a secured backend.
- **Least privilege:** one user-assigned managed identity for the Backstage app, with explicit, minimal role assignments.
- Every input has a `description` and a `type`. Use `validation` blocks where values are enumerated.
- **Agent rules:**
  - Never run `apply` or `destroy` against a real subscription unless explicitly asked.
  - Never commit `.tfstate`, `.tfvars` containing real IDs, or secrets.
  - Check current provider docs before using any resource argument. Don't rely on memory for argument names.
  - Update README (via `terraform-docs`), CHANGELOG and ADRs in the same PR as the change.

---

## 3. Target architecture (v1)

```
                 Entra ID app registration (SSO)
                              │
Users ──HTTPS──► Container App "backstage" (port 7007)
                   │  user-assigned managed identity
                   ├──► PostgreSQL Flexible Server (backstage DB)
                   ├──► Key Vault (secrets via KV references)
                   ├──► Storage account / blob "techdocs"
                   ├──► Azure Container Registry (image pull)
                   └──► (optional) Reader on subscriptions → Resource Graph
                 Container Apps Environment ──► Log Analytics
```

Two network shapes, selected by `network_mode`:
- `public`: public endpoints locked down with firewall rules where possible. Use this for demos and dev.
- `private`: VNet, ACA environment in a delegated subnet, Postgres with VNet integration, private endpoints for Key Vault, storage and ACR, and private DNS zones. Use this as the enterprise shape.

---

## 4. Repository layout

```
.
├── main.tf                 # wires submodules based on switches
├── variables.tf
├── outputs.tf
├── versions.tf
├── locals.tf               # naming, tags, sku maps
├── modules/
│   ├── observability/      # Log Analytics (+ optional App Insights)
│   ├── registry/           # ACR
│   ├── secrets/            # Key Vault (RBAC mode)
│   ├── database/           # Postgres Flexible Server + database
│   ├── storage/            # TechDocs storage account + container
│   ├── identity/           # user-assigned identity + role assignments
│   ├── network/            # VNet, subnets, private DNS (private mode only)
│   ├── compute-aca/        # Container Apps environment + app
│   ├── entra/              # app registration, SP, secret, redirect URIs
│   └── edge/               # Front Door + WAF (optional, later phase)
├── examples/
│   ├── minimal/            # public, smallest SKUs, placeholder image
│   └── private/            # private networking
├── tests/
│   ├── unit/               # terraform test with mock_provider (no Azure)
│   └── e2e/                # terraform test against real Azure (manual)
├── docs/
│   └── decisions/          # ADRs: NNNN-title.md, status in frontmatter
├── .github/workflows/
├── .tflint.hcl
├── .terraform-docs.yml
├── CHANGELOG.md
├── LICENSE                 # MIT or Apache-2.0 (public repo)
└── README.md
```

---

## 5. Module interface (root)

Inputs, as a starting point. Keep the list short.

| Variable | Type | Default | Notes |
|---|---|---|---|
| `name_prefix` | string | — | e.g. `bstg` |
| `location` | string | `uksouth` | |
| `resource_group_name` | string | `null` | create one if null |
| `environment` | string | `dev` | used in names/tags |
| `network_mode` | string | `public` | `public` \| `private` |
| `sku_tier` | string | `small` | `small` \| `standard`; maps to Postgres/ACA/KV SKUs in `locals.tf` |
| `container_image` | string | placeholder hello-world image | full image ref incl. tag |
| `custom_domain` | object | `null` | hostname + cert options |
| `enable_entra_sso` | bool | `true` | |
| `enable_msgraph_ingestion` | bool | `false` | adds Graph application permissions; needs admin consent |
| `resource_graph_reader_scopes` | list(string) | `[]` | subscription/MG IDs Backstage may read |
| `allowed_ip_ranges` | list(string) | `[]` | public mode ingress restriction |
| `vnet_address_space` | list(string) | `["10.60.0.0/16"]` | private mode only |
| `app_env` | map(string) | `{}` | extra non-secret env vars |
| `app_secrets` | map(string) | `{}` | extra secrets → Key Vault → container secrets |
| `tags` | map(string) | `{}` | |

Outputs: `backstage_url`, `container_app_name`, `resource_group_name`, `managed_identity_client_id`, `managed_identity_principal_id`, `acr_login_server`, `key_vault_uri`, `techdocs_storage_account`, `techdocs_container`, `postgres_fqdn`, `entra_client_id`, `entra_tenant_id`.

`sku_tier` map (agent to confirm valid SKU names against current docs):
- `small`: Postgres Burstable B1ms, 32 GB; ACA Consumption, 0.5 vCPU / 1 Gi, min 1 replica; ACR Basic.
- `standard`: Postgres General Purpose D2ds, zone-redundant HA optional; ACA 1 vCPU / 2 Gi, min 2 replicas; ACR Standard (Premium required in private mode for private endpoints).

---

## 6. Backstage runtime contract

The module must give the container everything a standard Backstage backend needs. Document this contract in the README, because the app repo depends on it.

| Env var | Source |
|---|---|
| `POSTGRES_HOST`, `POSTGRES_PORT`, `POSTGRES_USER` | module outputs |
| `POSTGRES_PASSWORD` | Key Vault secret reference |
| `AUTH_MICROSOFT_CLIENT_ID`, `AUTH_MICROSOFT_TENANT_ID` | Entra module |
| `AUTH_MICROSOFT_CLIENT_SECRET` | Key Vault secret reference |
| `TECHDOCS_STORAGE_ACCOUNT`, `TECHDOCS_CONTAINER` | storage module |
| `AZURE_CLIENT_ID` | managed identity client ID (for `@azure/identity`) |
| `APP_BASE_URL`, `BACKEND_BASE_URL` | computed from ingress FQDN / custom domain |

- Ingress target port `7007`.
- Health probes: liveness `/.well-known/backstage/health/v1/liveness`, readiness `/.well-known/backstage/health/v1/readiness`. Verify these paths against current Backstage docs, and make them overridable inputs.
- Entra redirect URI: `${APP_BASE_URL}/api/auth/microsoft/handler/frame`.

Role assignments for the app identity:
- `AcrPull` on ACR.
- `Key Vault Secrets User` on Key Vault.
- `Storage Blob Data Contributor` on the TechDocs container.
- `Reader` on each `resource_graph_reader_scopes` entry.

---

## 7. Phases and acceptance criteria

### Phase 0: Scaffold
- Repo layout above, `versions.tf`, empty submodules, LICENSE, README skeleton.
- `.tflint.hcl` with the azurerm ruleset, `.terraform-docs.yml`, pre-commit config (fmt, validate, tflint, terraform-docs).
- ADR-0001 "Record architecture decisions" and ADR-0002 "Plain azurerm resources over AVM".
- **Done when** `terraform init && terraform validate` passes on the empty root and CI runs green.

### Phase 1: Core platform (public mode)
- observability, registry, secrets, database, storage, identity and compute-aca submodules.
- Postgres admin password generated with `random_password` and stored in Key Vault. Create the `backstage` database.
- Container App pulls via managed identity and reads secrets via Key Vault references, with no plain-text secrets in the app definition.
- `examples/minimal` deploys with a placeholder image (e.g. the ACA hello-world image) and outputs a working URL.
- Unit tests with `mock_provider` covering naming, the sku map, and that `public` mode creates no network resources.
- **Done when** `examples/minimal` applies cleanly into a test subscription, the URL returns 200, and `destroy` leaves nothing behind.

### Phase 2: Entra SSO
- `azuread_application` + service principal + client secret (rotated via `time_rotating`), secret written to Key Vault.
- Redirect URI derived from the app URL. Delegated Graph permissions: `openid`, `profile`, `email`, `offline_access`, `User.Read`.
- With `enable_msgraph_ingestion = true`, add application permissions `User.Read.All` and `GroupMember.Read.All`. Document that admin consent is a manual step unless the deploying identity has the rights.
- **Done when** a stock Backstage image configured for the Microsoft auth provider lets a tenant user sign in.

### Phase 3: Backstage wiring and docs
- Full env var contract from section 6, health probes, `app_env` / `app_secrets` passthrough.
- README section "Building your Backstage image for this module": the `app-config.production.yaml` snippet for database, auth, TechDocs (`azureBlobStorage` publisher) and the Azure integration.
- **Done when** a real Backstage image built from `create-app` with that config runs: catalog loads, sign-in works, TechDocs publishes to blob.

### Phase 4: Private networking
- network submodule: VNet, ACA infrastructure subnet (size per current ACA docs for the chosen profile), Postgres delegated subnet, private endpoints subnet, private DNS zones and VNet links.
- ACA environment internal-only. Postgres VNet-integrated. Key Vault, storage and ACR behind private endpoints with public access disabled.
- `examples/private` (needs a jump box or Front Door to reach it; document both options).
- **Done when** `examples/private` applies, the app is reachable only from inside the VNet, and checkov finds no public-access findings.

### Phase 5: Edge (optional)
- Front Door Premium + WAF policy with a private link origin to the internal ACA environment, plus custom domain and managed cert.
- **Done when** the app is reachable publicly only via Front Door with WAF in prevention mode.

### Phase 6: Hardening and v1.0.0
- Diagnostic settings to Log Analytics on every resource that supports them.
- Optional Postgres HA and backup retention inputs. Optional resource locks.
- Review all outputs and variables, add an upgrade guide, tag `v1.0.0`.

### Later (not v1)
- An AKS compute option (`compute = "aks"`) as `modules/compute-aks`.
- Entra (passwordless) auth to Postgres from Backstage.
- An Azure DevOps pipeline template equivalent to the GitHub workflows.

---

## 8. CI/CD (GitHub Actions)

- **`pr.yml`** (every PR): `terraform fmt -check`, `validate` (Terraform and OpenTofu), `tflint`, `checkov` (or `trivy config`), `terraform test tests/unit`, plus a check that `terraform-docs` output is current.
- **`e2e.yml`** (manual `workflow_dispatch`): OIDC login to Azure via a federated credential (no stored secrets), apply `examples/minimal`, run `tests/e2e`, always destroy.
- **`release.yml`**: release-please for semver tags and CHANGELOG from conventional commits.

---

## 9. Definition of done (every PR)

- CI green.
- README inputs/outputs regenerated.
- CHANGELOG entry via conventional commit.
- ADR added if a design choice was made or reversed.
- No secrets, state or real tenant IDs committed.
