variable "kuiper_environment" {
  type        = string
  description = "Kuiper environment to consume."
  default     = "prod"
}

variable "knowledge_base_id" {
  type        = string
  description = "Optional direct knowledge base id override."
  default     = ""
}

variable "data_source_id" {
  type        = string
  description = "Optional direct data source id override."
  default     = ""
}

variable "documents_bucket_name" {
  type        = string
  description = "Optional direct documents bucket name override."
  default     = ""
}

variable "documents_bucket_arn" {
  type        = string
  description = "Optional direct documents bucket ARN override."
  default     = ""
}
