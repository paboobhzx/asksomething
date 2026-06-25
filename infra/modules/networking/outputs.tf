output "vpc_id" {
  value = local.vpc_id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "private_route_table_id" {
  value = aws_route_table.private.id
}

output "s3_endpoint_id" {
  value = try(aws_vpc_endpoint.s3[0].id, null)
}

output "dynamodb_endpoint_id" {
  value = try(aws_vpc_endpoint.dynamodb[0].id, null)
}

output "lambda_sg_id" {
  value = aws_security_group.lambda.id
}
