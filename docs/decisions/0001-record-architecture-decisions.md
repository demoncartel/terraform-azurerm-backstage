---
status: accepted
date: 2026-11-28
---

# 0001. Record architecture decisions

## Context

This module is consumed by client teams who were not in the room when design
choices were made. They need to know why the module looks the way it does
before they fork or extend it.

## Decision

We record architecturally significant decisions as lightweight ADRs in
`docs/decisions/`, named `NNNN-title-in-kebab-case.md`, with `status`
(`proposed`, `accepted`, `superseded by NNNN`, `deprecated`) and `date` in YAML
frontmatter. An ADR is added in the same PR as the change it describes. A
decision is reversed by a new ADR that supersedes the old one; old ADRs are
never rewritten.

## Consequences

- Every PR that makes or reverses a design choice includes an ADR.
- Reviewers can reject a PR that changes a recorded decision without a new ADR.
