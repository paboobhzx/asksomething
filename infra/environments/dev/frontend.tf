data "aws_route53_zone" "primary" {
  name         = "pablobhz.cloud."
  private_zone = false
}

module "frontend" {
  source          = "../../modules/frontend-cdn"
  name_prefix     = local.name_prefix
  domain_name     = "dev.asksomething.pablobhz.cloud"
  route53_zone_id = data.aws_route53_zone.primary.zone_id
}

