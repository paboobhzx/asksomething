# lambda-private module

Private Lambda wrapper for workers that must run inside a VPC.

Inputs match `lambda-public` plus VPC configuration:

- `subnet_ids`
- `security_group_ids`

The module creates:

- the Lambda function
- an IAM execution role
- a CloudWatch log group with retention
- a `live` alias
- VPC configuration on the Lambda

