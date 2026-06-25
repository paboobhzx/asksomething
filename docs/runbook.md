# Runbook

## API 5xx alarm

Meaning:
API Gateway is returning server-side failures.

Check first:
- API Gateway access logs in `/aws/apigateway/<env-api-name>`
- Lambda logs in `/aws/lambda/<env-lambda-name>`

Common causes:
- Bedrock failure or timeout
- malformed Lambda response
- IAM regression on Bedrock or DynamoDB

Mitigation:
- inspect the latest Lambda error
- verify `KNOWLEDGE_BASE_ID`, `MODEL_ID`, and table permissions
- send a direct test request to `/v1/ask`

## Lambda errors alarm

Meaning:
The ask Lambda is failing at execution time.

Check first:
- CloudWatch Logs for the function
- recent deploy diff

Common causes:
- invalid environment variable
- Bedrock permission failure
- serialization bug at the handler boundary

Mitigation:
- inspect the latest stack trace
- compare live env vars with Terraform
- rerun a single test request with known-good input

## Lambda p95 latency alarm

Meaning:
The Lambda is succeeding too slowly.

Check first:
- Lambda duration metrics
- Bedrock latency metrics on the dashboard

Common causes:
- Bedrock latency spike
- oversized prompt context
- repeated retries on transient failures

Mitigation:
- confirm external dependency latency
- reduce retrieval payload size if needed
- verify retry policy is bounded

## DynamoDB throttle alarm

Meaning:
Query-history writes are throttling or callers are generating DynamoDB user errors.

Check first:
- table metrics on the dashboard
- Lambda logs around write failures

Common causes:
- malformed item shape
- unexpected burst traffic
- table policy regression

Mitigation:
- inspect the failed PutItem payload
- confirm PAY_PER_REQUEST is still enabled
- check whether a recent change expanded write volume

## CloudFront 5xx alarm

Meaning:
The CDN cannot consistently fetch or serve the frontend.

Check first:
- CloudFront distribution status
- S3 bucket policy for the OAC

Common causes:
- invalid bucket policy
- missing origin asset
- bad origin access control configuration

Mitigation:
- verify `index.html` exists in the bucket
- verify the S3 bucket policy still allows the CloudFront distribution ARN
- invalidate CloudFront after redeploy if assets were updated

## Private worker

Meaning:
The hourly private Lambda worker should run inside the private subnet, read recent query history from DynamoDB, write a summary item back, and archive the batch to S3.

Check first:
- CloudWatch log group `/aws/lambda/<env>-lambda-worker`
- the EventBridge rule for the hourly schedule
- the worker archive bucket

Common causes:
- missing VPC route association for the private subnet
- missing `dynamodb:Scan` or `s3:PutObject` permission
- accidental NAT gateway or public route added to the private subnet

Mitigation:
- confirm the worker log group exists and the latest invocation succeeded
- verify the private subnet only has gateway endpoint routing
- run a network test from the worker to confirm internet access is blocked

How to verify isolation:

```python
import urllib.request

try:
    urllib.request.urlopen("https://example.com", timeout=3)
    print("ERROR: internet is reachable")
except Exception as exc:
    print(f"OK: internet is blocked ({exc})")
```
