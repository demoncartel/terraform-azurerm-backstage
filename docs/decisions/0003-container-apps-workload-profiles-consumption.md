---
status: accepted
date: 2026-11-28
---

# 0003. Container Apps: workload-profiles environment running the Consumption profile

## Context

Azure Container Apps offers two environment types: the legacy
consumption-only environment and the workload-profiles environment. A
workload-profiles environment can run the serverless `Consumption` profile
(same pay-per-use billing) alongside optional dedicated profiles. In a
custom VNet, consumption-only environments need a `/23` infrastructure subnet;
workload-profiles environments need a `/27` minimum. Switching between the two
types later forces replacement of the environment and every app in it.

## Decision

Always create a workload-profiles environment with a single `Consumption`
profile, in both network modes, and run the Backstage app on that profile.

## Consequences

- Same cost profile as consumption-only for a single small app.
- Smaller subnet requirement in private mode.
- Dedicated profiles (e.g. `D4`) can be added later without replacing the
  environment.
