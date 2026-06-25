# ADR 0002: Static SPA on S3 and CloudFront

## Status

Accepted

## Context

The frontend is an operational interface, not a server-rendered app, and it needs low-cost global delivery.

## Decision

- Build the UI as a static React SPA.
- Host it in S3.
- Serve it through CloudFront with an origin access control.
- Keep the API base URL configurable at build time.

## Consequences

- Deployment is simple and cheap.
- The UI can be invalidated independently of backend changes.
- Client-side runtime configuration remains limited to a small set of environment variables.
