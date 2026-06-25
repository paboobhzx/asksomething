# ADR 0001: GitHub OIDC and environment-gated promotion

## Status

Accepted

## Context

The repository needs repeatable Terraform apply and deployment automation without long-lived AWS keys in GitHub.

## Decision

- Use GitHub OIDC to assume the AWS deployment role.
- Store repository-level AWS/Terraform wiring in GitHub variables.
- Gate production promotion behind the GitHub `prod` environment.
- Promote production only from version tags.

## Consequences

- No static AWS credentials need to be committed or rotated in the repository.
- CI can operate with the same account and state plumbing as manual releases.
- Production deploys require explicit environment approval.
