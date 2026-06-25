# ADR 0004: Kuiper data through SSM parameters

## Status

Accepted

## Context

asksomething depends on Kuiper-owned identifiers, but it should not own those upstream resources.

## Decision

- Read the knowledge base, document bucket, and related identifiers from SSM Parameter Store.
- Keep Kuiper resource creation and mutation outside of this repository.
- Fail Terraform plans when the required SSM contract is missing.

## Consequences

- Ownership boundaries remain clear.
- asksomething can be redeployed without recreating Kuiper data.
- A missing or rotated Kuiper contract is surfaced early in plan or apply.
