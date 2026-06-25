# Testing

## Layers

- `app/api/tests/`: unit tests for the ask services and worker logic.
- `scripts/api-smoke.mjs`: smoke checks against deployed HTTP endpoints.
- `app/frontend/tests/e2e/`: browser tests driven by Playwright.

## What each layer proves

- Unit tests prove the handlers and services behave correctly against mocked dependencies.
- Smoke tests prove the deployed HTTP surface is reachable and returns the expected JSON shapes.
- Playwright tests prove the frontend builds, renders, and drives the core user paths in a browser.

## What they do not prove

- Unit tests do not prove AWS integrations work live.
- Smoke tests do not prove the frontend layout is visually perfect.
- Browser tests do not prove Bedrock, DynamoDB, SES, or S3 are healthy.

## Local commands

- `cd app/api && pytest -v`
- `node scripts/api-smoke.mjs` with `API_BASE_URL` set
- `cd app/frontend && npm run build`
- `cd app/frontend && npm run test:e2e`

## CI placement

- API unit tests run on pull requests.
- Browser tests run against the frontend build on pull requests.
- Smoke tests run after the deployed environment is updated, against the live dev or prod endpoints.
