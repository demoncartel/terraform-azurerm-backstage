---
status: accepted
date: 2026-11-28
---

# 0004. Secrets via Key Vault references; generated secrets live in state

## Context

Backstage needs a Postgres password and (from Phase 2) an Entra client secret.
Container Apps can hold secret values inline or reference Key Vault secrets
through a managed identity.

## Decision

- Terraform generates secrets (`random_password`, `azuread_application_password`)
  and writes them to a Key Vault in RBAC mode.
- The Container App references them by **versionless** secret ID through the
  app's user-assigned identity, so rotation does not require a new revision
  definition. No secret value appears in the Container App resource.
- The deploying identity is granted `Key Vault Secrets Officer` on the vault,
  followed by a short `time_sleep` for RBAC propagation.

## Consequences

- Generated secret values are stored in Terraform state (write-only
  attributes need Terraform >= 1.11, above our `>= 1.9` floor). State must
  live in a secured, encrypted backend with restricted access. Revisit when
  the floor moves to 1.11.
- In public mode, Postgres allows connections from Azure services because
  Consumption-plan Container Apps have no fixed egress IP. The server still
  requires TLS and a 32-character password. Private mode removes the public
  endpoint entirely.
