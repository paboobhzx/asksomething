# asksomething

`asksomething` is a serverless RAG query platform built on the Kuiper knowledge base.
The repository is organized around Terraform-managed infrastructure, a static browser UI,
versioned Lambda handlers, and CI/CD that keeps the operating model reproducible.

## Current status

- Prod frontend: `https://asksomething.pablobhz.cloud`
- Dev frontend: `https://dev.asksomething.pablobhz.cloud`
- Dev API custom domain: `https://api.dev.asksomething.pablobhz.cloud`
- Prod API custom domain: `https://api.asksomething.pablobhz.cloud`
- The frontend, upload flow, feedback flow, and ask API are all implemented
- The private worker and observability layer are in place

## Operating model

- `main` is the integration branch.
- Pull requests run unit, infrastructure, and browser checks.
- Pushes to `main` apply the `dev` stack and publish the dev frontend.
- Version tags `v*` promote to `prod` behind the GitHub `prod` environment gate.
- Drift detection runs on a schedule and opens or updates a GitHub issue when Terraform diverges.

## GitHub setup

Required repository variables:

- `AWS_ROLE_ARN`
- `TF_STATE_BUCKET`
- `TF_LOCK_TABLE`
- `DEV_API_BASE_URL`
- `PROD_API_BASE_URL`
- `DEV_FRONTEND_URL`
- `PROD_FRONTEND_URL`

Required GitHub environment:

- `prod`

Recommended settings for `prod`:

- required reviewers enabled
- no secret material stored in the repo

## Verification surface

- `app/api/tests/`: unit tests for the service layer
- `scripts/api-smoke.mjs`: live endpoint smoke tests
- `app/frontend/tests/e2e/`: Playwright browser tests

## Documentation

- [Architecture](docs/architecture.md)
- [Cost control](docs/cost-control.md)
- [Deployment strategy](docs/deployment-strategy.md)
- [Testing](docs/testing.md)
- [Kuiper integration](docs/kuiper-integration.md)
- [Runbook](docs/runbook.md)

## Repository layout

- `bootstrap/` shared Terraform bootstrap stack
- `infra/` environment stacks and reusable Terraform modules
- `app/api/` Lambda application code
- `app/frontend/` React + Vite frontend
- `docs/` architecture, deployment, testing, and runbook documentation
- `memory/` daily change log
- `scripts/` build, deploy, and smoke helpers

## Guardrails

- Read `AGENTS.md` at startup
- Public copy: `public/instructions-general.md`
- Reusable baseline: `instructions-general.md`

## Round notes

- `R01` Bootstrap
- `R02` Networking
- `R03` Kuiper integration
- `R04` API v1
- `R05` Frontend hosting baseline
- `R06` Observability and alarms
- `R07` CI/CD automation
- `R08` API v2 and worker
- `R09` Frontend polish and operational docs
- `R10` Documentation, smoke tests, browser tests, and dump script updates
