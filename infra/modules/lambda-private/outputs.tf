output "function_name" {
  value = aws_lambda_function.this.function_name
}

output "function_arn" {
  value = aws_lambda_function.this.arn
}

output "invoke_arn" {
  value = aws_lambda_function.this.invoke_arn
}

output "live_alias_arn" {
  value = aws_lambda_alias.live.arn
}

output "live_alias_invoke_arn" {
  value = replace(aws_lambda_function.this.invoke_arn, aws_lambda_function.this.arn, aws_lambda_alias.live.arn)
}

output "current_version" {
  value = aws_lambda_function.this.version
}

