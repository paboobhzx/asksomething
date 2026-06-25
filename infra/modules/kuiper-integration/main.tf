data "aws_ssm_parameter" "knowledge_base_id" {
  count = var.knowledge_base_id == "" ? 1 : 0
  name  = "/kuiper/${var.kuiper_environment}/bedrock/knowledge-base-id"
}

data "aws_ssm_parameter" "data_source_id" {
  count = var.data_source_id == "" ? 1 : 0
  name  = "/kuiper/${var.kuiper_environment}/bedrock/data-source-id"
}

data "aws_ssm_parameter" "documents_bucket_name" {
  count = var.documents_bucket_name == "" ? 1 : 0
  name  = "/kuiper/${var.kuiper_environment}/s3/documents-bucket-name"
}

data "aws_ssm_parameter" "documents_bucket_arn" {
  count = var.documents_bucket_arn == "" ? 1 : 0
  name  = "/kuiper/${var.kuiper_environment}/s3/documents-bucket-arn"
}
