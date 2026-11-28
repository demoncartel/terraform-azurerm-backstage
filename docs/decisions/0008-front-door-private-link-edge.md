---
status: accepted
date: 2026-11-28
---

# 0008. Front Door Premium with a Private Link origin as the public edge

## Context

The private shape leaves Backstage reachable only inside the VNet. Many
clients still need internet access for staff, behind a WAF and on their own
domain.

## Decision

- An optional `edge` submodule (`enable_front_door`) creates Front Door
  Premium, a WAF policy in Prevention mode (DRS 2.1 + Bot Manager 1.1), a
  route for `/*` with HTTPS redirect, and an optional custom domain with a
  Front Door managed certificate.
- The origin uses Private Link (`target_type = "managedEnvironments"`) to the
  internal Container Apps environment. Front Door is therefore allowed only
  in `private` mode; in public mode the app would also be reachable directly,
  bypassing the WAF.
- When Front Door is enabled, it owns `custom_domain` and the public URL.

## Consequences

- One manual step: approving the Private Link connection on the environment.
  azurerm has no resource for this; it is documented in the README.
- Premium SKU cost applies (base fee plus requests). Clients that do not need
  internet exposure keep `enable_front_door = false`.
