# Bootstrap stack

Provisions the shared infrastructure every other stack in this project depends on:

- S3 bucket + DynamoDB lock for Terraform remote state
- GitHub OIDC identity provider + IAM role for keyless CI/CD
- AWS Budgets with email alerts at 50% actual and 100% forecasted spend

This stack runs once, with local Terraform state, before any other stack exists. After it applies, the outputs configure the backend for every stack under `infra/environments/`.

## Apply

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your GitHub org/repo and notification email.

terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

## One-time manual steps after apply

1. Activate Cost Allocation Tag in AWS Billing for `Project`.
2. Set GitHub Actions repository variable `AWS_ROLE_ARN` to the `github_actions_role_arn` output.

