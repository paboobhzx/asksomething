resource "aws_iam_role" "this" {
  name = "${var.function_name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "basic" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

locals {
  use_canary_routing = var.enable_alias_canary && var.stable_version != "" && var.stable_version != aws_lambda_function.this.version && var.canary_weight > 0
  live_version       = local.use_canary_routing ? var.stable_version : aws_lambda_function.this.version
}

data "external" "bundle" {
  program = [
    "bash",
    "${path.root}/../../../scripts/build-lambda-json.sh",
  ]

  query = {
    function_name = var.function_name
    source_dir    = var.source_dir
  }
}

resource "aws_lambda_function" "this" {
  function_name    = var.function_name
  description      = var.description
  role             = aws_iam_role.this.arn
  handler          = var.handler
  runtime          = var.runtime
  architectures    = [var.architecture]
  memory_size      = var.memory_mb
  timeout          = var.timeout_seconds
  filename         = data.external.bundle.result.zip_path
  source_code_hash = filebase64sha256(data.external.bundle.result.zip_path)
  publish          = true

  environment {
    variables = var.environment_variables
  }
}

resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.log_retention_days
}

resource "aws_lambda_alias" "live" {
  name             = "live"
  function_name    = aws_lambda_function.this.function_name
  function_version = local.live_version

  dynamic "routing_config" {
    for_each = local.use_canary_routing ? [1] : []
    content {
      additional_version_weights = {
        (aws_lambda_function.this.version) = var.canary_weight
      }
    }
  }
}

resource "aws_iam_role_policy" "inline" {
  count = length(var.inline_policy_statements) > 0 ? 1 : 0
  name  = "${var.function_name}-inline"
  role  = aws_iam_role.this.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = var.inline_policy_statements
  })
}
