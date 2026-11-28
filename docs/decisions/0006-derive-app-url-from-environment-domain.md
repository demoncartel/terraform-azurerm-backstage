---
status: accepted
date: 2026-11-28
---

# 0006. Derive the app URL from the Container Apps environment domain

## Context

The Entra app registration needs the redirect URI
`<base url>/api/auth/microsoft/handler/frame`, and the Container App needs the
registration's client ID and secret as configuration. Reading the URL from the
Container App resource (`ingress[0].fqdn`) creates a dependency cycle.

## Decision

Compute the default URL as `https://<app name>.<environment default_domain>`,
which is the FQDN Azure assigns to an app with external ingress (also for
internal-load-balancer environments, where it resolves only inside the VNet).
A custom domain or Front Door hostname overrides it. The Entra module depends
on the environment, not the app.

## Consequences

- No cycle; one `apply` creates everything.
- The Entra client secret rotates via `time_rotating` (default 180 days) on the
  first apply after the rotation date. The previous secret stays valid for a
  30-day grace period. Schedule regular applies (or the e2e pipeline) so
  rotation actually happens.
- Admin consent for Graph permissions is a manual portal step unless
  `entra_grant_admin_consent = true` and the deployer holds Privileged Role
  Administrator.
