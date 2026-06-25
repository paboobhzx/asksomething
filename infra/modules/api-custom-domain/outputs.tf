output "domain_name" {
  value = aws_apigatewayv2_domain_name.this.domain_name
}

output "url" {
  value = "https://${var.domain_name}"
}
