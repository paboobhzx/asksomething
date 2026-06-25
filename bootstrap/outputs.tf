output "state_bucket_name" {
  description = "S3 bucket that stores Terraform remote state for all stacks in this project."
  value       = aws_s3_bucket.tfstate.bucket
}

output "state_bucket_arn" {
  description = "ARN of the Terraform state S3 bucket."
  value       = aws_s3_bucket.tfstate.arn
}

output "state_lock_table_name" {
  description = "DynamoDB table used for Terraform state locking."
  value       = aws_dynamodb_table.tfstate_lock.name
}

output "github_actions_role_arn" {
  description = "ARN of the IAM role that GitHub Actions workflows assume via OIDC. Set this as the AWS_ROLE_ARN repository variable in GitHub."
  value       = aws_iam_role.github_actions.arn
}

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC identity provider."
  value       = local.github_oidc_provider_arn
}

output "aws_region" {
  description = "AWS region this stack was deployed to."
  value       = var.aws_region
}

output "account_id" {
  description = "AWS account ID where this project is deployed."
  value       = local.account_id
}
