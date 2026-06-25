output "vpc_id" {
  value = module.networking.vpc_id
}

output "private_subnet_id" {
  value = module.networking.private_subnet_id
}

output "private_route_table_id" {
  value = module.networking.private_route_table_id
}

output "api_invoke_url" {
  value = module.api.api_endpoint
}

output "frontend_bucket_name" {
  value = module.frontend.bucket_name
}

output "frontend_distribution_id" {
  value = module.frontend.distribution_id
}

output "frontend_url" {
  value = module.frontend.custom_domain_url
}

output "alerts_topic_arn" {
  value = module.observability.sns_topic_arn
}

output "api_custom_domain_url" {
  value = module.api_custom_domain.url
}

output "ask_v2_current_version" {
  value = module.ask_v2.current_version
}
