variable "name_prefix" {
  type = string
}

variable "notification_email" {
  type    = string
  default = ""
}

variable "api_id" {
  type = string
}

variable "api_stage_name" {
  type    = string
  default = "$default"
}

variable "lambda_function_name" {
  type = string
}

variable "dynamodb_table_name" {
  type = string
}

variable "cloudfront_distribution_id" {
  type = string
}

variable "model_id" {
  type = string
}
