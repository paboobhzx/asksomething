locals {
  environment = "prod"
  name_prefix = "${var.project_name}-${local.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = local.environment
    ManagedBy   = "Terraform"
    Repository  = "https://github.com/${var.github_org}/${var.github_repo}"
    CostCenter  = "portfolio"
    Owner       = var.owner
    Component   = "environment-root"
  }
}

