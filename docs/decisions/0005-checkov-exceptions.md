---
status: accepted
date: 2026-11-28
---

# 0005. Checkov runs blocking; exceptions are listed with reasons

## Context

Checkov scans the module statically. It cannot evaluate `network_mode`, so
checks that require private endpoints or disabled public access fail on code
paths that are intentionally public in `public` mode. Other checks require
features outside v1 scope (customer-managed keys, geo-replication).

## Decision

Checkov stays a blocking CI check. Every exception is listed in
`.checkov.yaml` with a one-line reason. Public-mode exceptions were reviewed when private mode landed (ADR-0007).
Because checkov cannot evaluate the `network_mode` conditionals, private
mode's "no public access" guarantee is asserted by unit tests instead.

## Consequences

- Any new finding fails the PR until it is fixed or a reasoned exception is
  added in review.
- The exception list documents the module's known security trade-offs.
