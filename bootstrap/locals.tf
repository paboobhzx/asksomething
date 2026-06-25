data "aws_caller_identity" "current" {}

locals {
  environment              = "shared"
  name_prefix              = "${var.project_name}-${local.environment}"
  account_id               = data.aws_caller_identity.current.account_id
  github_oidc_provider_arn = "arn:aws:iam::${local.account_id}:oidc-provider/token.actions.githubusercontent.com"

  common_tags = {
    Project     = var.project_name
    Environment = local.environment
    ManagedBy   = "Terraform"
    Repository  = "https://github.com/${var.github_org}/${var.github_repo}"
    CostCenter  = "portfolio"
    Owner       = var.owner
    Component   = "bootstrap"
  }
}
