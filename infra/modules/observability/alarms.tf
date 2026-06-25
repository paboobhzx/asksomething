resource "aws_cloudwatch_metric_alarm" "api_5xx" {
  alarm_name          = "${var.name_prefix}-alarm-api-5xx"
  alarm_description   = "API Gateway 5xx responses exceeded threshold."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "5xx"
  namespace           = "AWS/ApiGateway"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    ApiId = var.api_id
    Stage = var.api_stage_name
  }
}

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${var.name_prefix}-alarm-lambda-errors"
  alarm_description   = "Lambda errors exceeded threshold."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 3
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    FunctionName = var.lambda_function_name
  }
}

resource "aws_cloudwatch_metric_alarm" "lambda_p95_latency" {
  alarm_name          = "${var.name_prefix}-alarm-lambda-p95-latency"
  alarm_description   = "Lambda p95 duration exceeded threshold."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Duration"
  namespace           = "AWS/Lambda"
  period              = 300
  extended_statistic  = "p95"
  threshold           = 8000
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    FunctionName = var.lambda_function_name
  }
}

resource "aws_cloudwatch_metric_alarm" "ddb_throttles" {
  alarm_name          = "${var.name_prefix}-alarm-ddb-throttles"
  alarm_description   = "DynamoDB throttles or user errors detected."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 0
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  metric_query {
    id          = "total"
    expression  = "throttles + usererrors"
    label       = "TotalDynamoDbErrors"
    return_data = true
  }

  metric_query {
    id = "throttles"

    metric {
      metric_name = "ThrottledRequests"
      namespace   = "AWS/DynamoDB"
      period      = 300
      stat        = "Sum"
      dimensions = {
        TableName = var.dynamodb_table_name
      }
    }
  }

  metric_query {
    id = "usererrors"

    metric {
      metric_name = "UserErrors"
      namespace   = "AWS/DynamoDB"
      period      = 300
      stat        = "Sum"
      dimensions = {
        TableName = var.dynamodb_table_name
      }
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "cloudfront_5xx" {
  alarm_name          = "${var.name_prefix}-alarm-cdn-5xx-rate"
  alarm_description   = "CloudFront 5xx error rate exceeded threshold."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "5xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = var.cloudfront_distribution_id
    Region         = "Global"
  }
}
