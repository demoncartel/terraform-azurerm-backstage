---
status: accepted
date: 2026-11-28
---

# 0009. Diagnostic settings by default; locks opt-in

## Context

Security reviews expect resource logs centrally, and production data stores
protected from accidental deletion. Locks also block `terraform destroy`,
which the e2e pipeline and demo environments rely on.

## Decision

- `enable_diagnostic_settings` (default `true`) sends `allLogs` and metrics to
  the module's Log Analytics workspace for every supporting resource: Log
  Analytics (audit), Key Vault, ACR, Postgres, the storage account (metrics)
  and its blob service (logs), the Container App (metrics), and when present
  the VNet, NSGs, Front Door and Application Insights. The Container Apps
  environment already streams to Log Analytics natively.
- `enable_resource_locks` (default `false`) adds `CanNotDelete` locks to
  Postgres, Key Vault, storage and ACR, not the resource group, so other
  resources can still be changed.
- `postgres_high_availability` (zone-redundant, `standard` tier only) and
  `postgres_backup_retention_days` (7-35) are exposed as inputs.

## Consequences

- Log Analytics ingestion costs grow with Postgres and WAF log volume; the
  workspace's 30-day retention keeps this bounded.
- Destroying a locked deployment takes two applies; see UPGRADING.md.
