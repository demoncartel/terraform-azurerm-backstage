---
status: accepted
date: 2026-11-28
---

# 0007. Private network shape

## Context

`network_mode = "private"` must remove public data-plane access while keeping
the module a single `apply`.

## Decision

- **Subnets** are carved from the first `/22` of `vnet_address_space`: a `/23`
  for Container Apps (delegated to `Microsoft.App/environments`; workload
  profiles need at least `/27`, and the `/23` leaves room to scale), a `/24`
  delegated to PostgreSQL Flexible Server and a `/24` for private endpoints.
  Each subnet gets an NSG with Azure's default rules.
- **Postgres** uses VNet integration (delegated subnet + private DNS zone
  `<prefix>-<env>.private.postgres.database.azure.com`), not a private
  endpoint. VNet integration is the long-standing GA option and needs no
  extra DNS zone. Public access is disabled.
- **Key Vault, storage (blob) and ACR** get private endpoints registered in
  `privatelink.*` zones linked to the VNet. Public access is disabled. ACR is
  forced to Premium, which private endpoints require.
- **Container Apps** environment is internal (internal load balancer). A
  private DNS zone for the environment's default domain, with `*` and `@` A
  records pointing at the environment's static IP, makes the app resolvable
  in the VNet.
- **Deployer access.** Terraform writes secrets to Key Vault over its data
  plane. Runners inside the VNet need nothing extra. Runners outside it list
  their egress IPs in `deployer_ip_ranges`; Key Vault then keeps a public
  endpoint with the firewall set to deny all other traffic. Storage needs no
  exception, because the container is created through the management plane
  (`storage_account_id`).

## Consequences

- The private DNS zones are created per deployment. Organisations with
  central hub DNS will want to bring their own zones; this is a candidate
  input for a later release.
- Checkov cannot evaluate `network_mode`, so it flags public-access
  attributes on both code paths. Unit tests (`tests/unit/network.tftest.hcl`)
  assert that private mode disables public network access on ACR, Key Vault,
  storage and Postgres. That assertion is the gate for this requirement.
