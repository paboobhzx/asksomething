# networking module

Creates a single-AZ VPC with one public subnet, one private subnet, and optional gateway endpoints for S3 and DynamoDB.

## Inputs

- `name_prefix` - required resource prefix, e.g. `asksomething-dev`
- `vpc_cidr` - VPC CIDR block, default `10.0.0.0/16`
- `public_subnet_cidr` - public subnet CIDR block, default `10.0.1.0/24`
- `private_subnet_cidr` - private subnet CIDR block, default `10.0.2.0/24`
- `availability_zone` - single AZ, default `us-east-1a`
- `enable_s3_endpoint` - default `true`
- `enable_dynamodb_endpoint` - default `true`

## Outputs

- `vpc_id`
- `public_subnet_id`
- `private_subnet_id`
- `private_route_table_id`
- `s3_endpoint_id`
- `dynamodb_endpoint_id`
- `lambda_sg_id`

