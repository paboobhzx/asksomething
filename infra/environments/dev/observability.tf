module "observability" {
  source = "../../modules/observability"

  name_prefix                = local.name_prefix
  notification_email         = var.alert_email
  api_id                     = module.api.api_id
  lambda_function_name       = module.ask_v1.function_name
  dynamodb_table_name        = module.query_history.name
  cloudfront_distribution_id = module.frontend.distribution_id
  model_id                   = "amazon.nova-pro-v1:0"
}

module "api_custom_domain" {
  source = "../../modules/api-custom-domain"

  domain_name     = "api.dev.asksomething.pablobhz.cloud"
  api_id          = module.api.api_id
  stage_name      = "$default"
  route53_zone_id = data.aws_route53_zone.primary.zone_id
}

resource "aws_cloudwatch_metric_alarm" "ask_v2_canary_errors" {
  alarm_name          = "${local.name_prefix}-alarm-v2-canary-errors"
  alarm_description   = "Ask v2 canary version reported Lambda errors."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  alarm_actions       = [module.observability.sns_topic_arn]
  ok_actions          = [module.observability.sns_topic_arn]

  dimensions = {
    FunctionName = module.ask_v2.function_name
    Resource     = "${module.ask_v2.function_name}:${module.ask_v2.current_version}"
  }
}
