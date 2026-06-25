output "knowledge_base_id" {
  value = var.knowledge_base_id != "" ? var.knowledge_base_id : data.aws_ssm_parameter.knowledge_base_id[0].value
}

output "data_source_id" {
  value = var.data_source_id != "" ? var.data_source_id : data.aws_ssm_parameter.data_source_id[0].value
}

output "documents_bucket_name" {
  value = var.documents_bucket_name != "" ? var.documents_bucket_name : data.aws_ssm_parameter.documents_bucket_name[0].value
}

output "documents_bucket_arn" {
  value = var.documents_bucket_arn != "" ? var.documents_bucket_arn : data.aws_ssm_parameter.documents_bucket_arn[0].value
}
