resource "aws_apigatewayv2_api" "this" {
  name          = var.name
  protocol_type = "HTTP"

  dynamic "cors_configuration" {
    for_each = length(var.cors_allowed_origins) > 0 ? [1] : []

    content {
      allow_headers = [
        "content-type",
        "authorization",
        "x-amz-date",
        "x-api-key",
        "x-amz-security-token",
      ]
      allow_methods = ["POST", "OPTIONS"]
      allow_origins = var.cors_allowed_origins
      max_age       = 86400
    }
  }
}

resource "aws_cloudwatch_log_group" "access" {
  name              = "/aws/apigateway/${var.name}"
  retention_in_days = var.log_retention_days
}

resource "aws_apigatewayv2_integration" "routes" {
  for_each               = var.routes
  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "AWS_PROXY"
  integration_uri        = each.value.lambda_invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "routes" {
  for_each  = var.routes
  api_id    = aws_apigatewayv2_api.this.id
  route_key = each.key
  target    = "integrations/${aws_apigatewayv2_integration.routes[each.key].id}"
}

resource "aws_apigatewayv2_stage" "this" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.access.arn
    format = jsonencode({
      requestId          = "$context.requestId"
      ip                 = "$context.identity.sourceIp"
      requestTime        = "$context.requestTime"
      httpMethod         = "$context.httpMethod"
      routeKey           = "$context.routeKey"
      status             = "$context.status"
      protocol           = "$context.protocol"
      responseLength     = "$context.responseLength"
      integrationError   = "$context.integrationErrorMessage"
      integrationStatus  = "$context.integrationStatus"
      integrationLatency = "$context.integrationLatency"
    })
  }

  dynamic "default_route_settings" {
    for_each = var.throttling_burst_limit == null && var.throttling_rate_limit == null ? [] : [1]

    content {
      detailed_metrics_enabled = true
      throttling_burst_limit   = var.throttling_burst_limit
      throttling_rate_limit    = var.throttling_rate_limit
    }
  }
}

resource "aws_lambda_permission" "routes" {
  for_each      = var.routes
  statement_id  = "allow-${substr(md5(each.key), 0, 12)}"
  action        = "lambda:InvokeFunction"
  function_name = each.value.lambda_function_name
  qualifier     = try(each.value.lambda_qualifier, null)
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/*/*"
}
