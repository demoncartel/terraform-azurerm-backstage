---
status: accepted
date: 2026-11-28
---

# 0002. Plain azurerm resources over Azure Verified Modules

## Context

Azure Verified Modules (AVM) provide well-tested, policy-aligned modules for
most Azure resources. They are also large: each wraps dozens of optional
features (locks, role assignments, diagnostic settings, private endpoints,
customer-managed keys) behind deep object variables, and pins its own provider
versions.

The audience for this module is client platform teams who need to read,
review and occasionally fork it. A Backstage deployment needs roughly a dozen
resources with a narrow, opinionated configuration.

## Decision

Submodules use plain `azurerm`, `azuread`, `random` and `time` resources. We do
not call AVM modules in v1.

## Consequences

- The whole module can be read top to bottom in an afternoon.
- Provider version constraints are ours alone; no transitive pins from AVM.
- We own correctness for things AVM would give us for free (diagnostic
  settings, private endpoint wiring, locks). These are implemented explicitly
  in the relevant submodules.
- Revisit after v1.0.0: if client teams start requesting AVM-only features
  (for example CMK everywhere), reconsider adopting AVM per submodule.
