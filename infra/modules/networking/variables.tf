variable "name_prefix" {
  type        = string
  description = "Resource name prefix, e.g. asksomething-dev"

  validation {
    condition     = can(regex("^asksomething-(dev|prod)$", var.name_prefix))
    error_message = "name_prefix must match asksomething-dev or asksomething-prod."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for the public subnet."
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  type        = string
  description = "CIDR block for the private subnet."
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone for the single-AZ layout."
  default     = "us-east-1a"
}

variable "existing_vpc_id" {
  type        = string
  description = "Optional existing VPC id to reuse instead of creating a new VPC."
  default     = null
}

variable "enable_s3_endpoint" {
  type        = bool
  description = "Whether to create the S3 gateway endpoint."
  default     = true
}

variable "enable_dynamodb_endpoint" {
  type        = bool
  description = "Whether to create the DynamoDB gateway endpoint."
  default     = true
}
