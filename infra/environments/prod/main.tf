module "networking" {
  source = "../../modules/networking"

  name_prefix     = local.name_prefix
  existing_vpc_id = "vpc-0346828cf512adae9"
}
