variable "name" {
  type = string
}

variable "routes" {
  type = map(object({
    lambda_invoke_arn    = string
    lambda_function_name = string
    lambda_qualifier     = optional(string)
  }))
}

variable "cors_allowed_origins" {
  type    = list(string)
  default = []
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "throttling_burst_limit" {
  type    = number
  default = null
}

variable "throttling_rate_limit" {
  type    = number
  default = null
}
