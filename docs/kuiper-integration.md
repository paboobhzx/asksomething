# Kuiper integration contract

asksomething reads Kuiper-owned identifiers from SSM Parameter Store.

## Parameter paths

- `/kuiper/{env}/bedrock/knowledge-base-id`
- `/kuiper/{env}/bedrock/data-source-id`
- `/kuiper/{env}/s3/documents-bucket-name`
- `/kuiper/{env}/s3/documents-bucket-arn`

## Ownership

- Kuiper writes these parameters.
- asksomething reads them only.
- No asksomething module creates or mutates Kuiper resources.

## Failure modes

- Missing parameters cause `terraform plan` to fail during data lookup.
- If Kuiper is destroyed or rotated, downstream consumers must rehydrate the SSM contract before deploying asksomething.

## Migration notes

When Kuiper moves to a new knowledge base or bucket, update the SSM values in Kuiper first, then re-run asksomething plans and applies.

