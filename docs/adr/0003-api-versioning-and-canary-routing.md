# ADR 0003: API versioning and canary routing

## Status

Accepted

## Context

The ask surface needs compatibility for the original flow while the richer v2 flow evolves.

## Decision

- Keep `/v1/ask` and `/v2/ask` as separate public routes.
- Route v2 through a Lambda `live` alias so canary weights can be managed without changing the API surface.
- Keep upload and feedback as separate routes instead of folding them into ask requests.

## Consequences

- Compatibility remains explicit.
- v2 can be promoted or rolled back independently of the API Gateway route structure.
- Client flows stay small and testable.
