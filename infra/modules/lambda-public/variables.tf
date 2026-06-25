variable "function_name" {
  type = string
}

variable "description" {
  type    = string
  default = null
}

variable "handler" {
  type = string
}

variable "runtime" {
  type    = string
  default = "python3.12"
}

variable "architecture" {
  type    = string
  default = "arm64"
}

variable "memory_mb" {
  type    = number
  default = 512
}

variable "timeout_seconds" {
  type    = number
  default = 30
}

variable "source_dir" {
  type = string
}

variable "environment_variables" {
  type    = map(string)
  default = {}
}

variable "inline_policy_statements" {
  type = list(object({
    Effect   = string
    Action   = list(string)
    Resource = list(string)
  }))
  default = []
}

variable "enable_alias_canary" {
  type    = bool
  default = false
}

variable "canary_weight" {
  type    = number
  default = 0.1
}

variable "stable_version" {
  type    = string
  default = ""
}

variable "log_retention_days" {
  type    = number
  default = 14
}
