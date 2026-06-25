variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "asksomething"
}

variable "github_org" {
  type = string
}

variable "github_repo" {
  type    = string
  default = "asksomething"
}

variable "owner" {
  type    = string
  default = "pablo.costa"
}

variable "alert_email" {
  type    = string
  default = ""
}

variable "ask_v2_stable_version" {
  type    = string
  default = ""
}
