# Cost Control

## Principles

- Prefer pay-per-use services over always-on infrastructure.
- Avoid fixed-cost network plumbing unless the design explicitly requires it.
- Keep retention periods intentional and short enough to support diagnosis without hoarding logs.
- Use service-native alarms and notifications before adding bespoke reporting systems.

## Repository choices

- No NAT gateway is used for the private worker path.
- CloudFront serves the frontend to avoid app servers.
- Lambdas are bounded by explicit timeouts and limited memory sizes.
- CloudWatch log groups are declared explicitly in Terraform with retention settings.

## Review checklist

Before introducing a new AWS resource or workflow loop, confirm:

1. There is a clear operational benefit.
2. The resource is only used when needed.
3. There is a defined retention or deletion path.
4. The monthly cost is compatible with the repository’s low-cost baseline.

## Do not add by default

- NAT gateways
- Interface endpoints
- ALBs
- Paid custom dashboards
- Unbounded retry loops
