# Deployment strategy

## Branching model

This repository follows trunk-based delivery:

- short-lived feature branches
- pull requests into `main`
- `main` is the integration branch

## Release path

- Pull request to `main`: run `terraform-plan`, `security-scan`, and `api-test`
- Merge to `main`: apply infrastructure to `dev`
- Tag `vMAJOR.MINOR.PATCH`: apply infrastructure to `prod` behind the GitHub `prod` environment approval gate

## GitHub repository variables

The workflows require these repository variables:

- `AWS_ROLE_ARN`
- `TF_STATE_BUCKET`
- `TF_LOCK_TABLE`

The smoke and browser jobs also use these repo variables when you want explicit live endpoints instead of Terraform outputs:

- `DEV_API_BASE_URL`
- `PROD_API_BASE_URL`
- `DEV_FRONTEND_URL`
- `PROD_FRONTEND_URL`

`AWS_ROLE_ARN` comes from the bootstrap output.
`TF_STATE_BUCKET` and `TF_LOCK_TABLE` should be set from the bootstrap outputs:

- `asksomething-shared-tfstate-288854271409`
- `asksomething-shared-tfstate-lock`

## GitHub environments

- `prod` is required for production Terraform and frontend promotion workflows.
- Configure required reviewers on `prod` so tag-based releases do not deploy automatically.
- No special environment is required for `dev`; it is controlled by main-branch workflows.

## Terraform workflow behavior

- `terraform-plan` runs for `dev` and `prod` on pull requests
- `api-test` runs on pull requests
- `frontend-test` runs on pull requests
- `terraform-apply-dev` runs on pushes to `main`
- `terraform-apply-prod` runs on version tags `v*`
- `drift-detection` runs daily at `03:00 UTC`

## Canary deployments

Canary rollout is introduced in the later API v2 round. The intended flow is:

1. publish a new Lambda version
2. route a small percentage of traffic through the `live` alias
3. observe errors and latency
4. promote to full traffic or roll back by removing the additional version weight

## Rollback

- Infrastructure rollback: re-run Terraform from the last known-good commit
- Frontend rollback: redeploy the previous artifact set and invalidate CloudFront
- Production promotion rollback: retag the previous known-good commit and re-run the prod workflow if necessary

## Drift remediation

- Daily drift detection opens or updates a GitHub issue when `terraform plan -detailed-exitcode` returns drift
- Review the issue, confirm whether the drift is expected, then correct the source of truth in Terraform or reconcile the external change

## Manual approval

The `prod` workflow depends on the GitHub Environment named `prod`.
Configure required reviewers there so tagged releases do not apply automatically.

## Frontend deploys

- `frontend-deploy-dev` publishes the static frontend to the `dev` bucket after changes on `main`
- `frontend-deploy-prod` publishes the static frontend for version tags

## Smoke checks

- Backend smoke tests hit the live API endpoints after deployment.
- Playwright tests run against a local build and preview server so browser behavior is verified before release.
