# Architecture

## System shape

asksomething is a serverless RAG application with four main surfaces:

- A static React frontend served from S3 and CloudFront
- Public HTTP API routes on API Gateway
- Lambda handlers for ask, upload, and feedback flows
- A private worker Lambda for downstream analytics

## Request flow

1. The browser uploads documents to `/upload`.
2. The browser submits a question and attachment metadata to `/v1/ask` or `/v2/ask`.
3. Lambda reads Kuiper-owned knowledge-base identifiers from SSM Parameter Store.
4. The ask handler retrieves context from Bedrock, generates an answer, and stores query history in DynamoDB.
5. The feedback form posts to `/feedback`, which sends email through SES.
6. The worker aggregates recent query history and archives summaries to S3.

## Environments

- `dev` is the integration environment and the default landing zone for main-branch changes.
- `prod` is promoted from version tags after the GitHub environment gate approves the release.

## Boundary choices

- Frontend deployment is static and CDN-backed to keep runtime cost low.
- API handlers are split by path and version so v1 compatibility and v2 evolution can coexist.
- Kuiper resources remain external to this repository and are consumed through SSM parameters only.
- Observability is built from service-native logs, metrics, and alarms instead of custom dashboards.

## Operational notes

- Terraform owns infrastructure shape.
- GitHub Actions owns validation, apply, deployment, and drift detection.
- The repository treats the docs and memory log as part of the operational surface, not optional commentary.
