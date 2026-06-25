variable "project_name" {
  description = "Project identifier used in resource naming and tags."
  type        = string
  default     = "asksomething"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,30}$", var.project_name))
    error_message = "project_name must be lowercase alphanumeric with hyphens, 3-31 chars, starting with a letter."
  }
}

variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "github_org" {
  description = "GitHub organization or username that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name (without org prefix)."
  type        = string
  default     = "asksomething"
}

variable "budget_notification_email" {
  description = "Email address that receives AWS Budgets alerts."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.budget_notification_email))
    error_message = "budget_notification_email must be a valid email address."
  }
}

variable "monthly_budget_limit_usd" {
  description = "Monthly cost budget limit in USD. Alerts fire at 50% actual and 100% forecasted."
  type        = number
  default     = 10

  validation {
    condition     = var.monthly_budget_limit_usd > 0 && var.monthly_budget_limit_usd <= 1000
    error_message = "monthly_budget_limit_usd must be between 1 and 1000."
  }
}

variable "owner" {
  description = "Resource owner identifier for cost allocation tags."
  type        = string
  default     = "pablo.costa"
}

