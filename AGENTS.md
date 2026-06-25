# asksomething Agent Guardrails

This repository follows the `asksomething` master execution plan. Read this file at startup before making changes.

## Operating rules

- Think before coding. Inspect the repo first and confirm current state before editing.
- Prefer the simplest solution that satisfies the request.
- Keep changes surgical. Touch only the files needed for the current task.
- Preserve unrelated user work, local edits, and formatting.
- Ask for clarification only when the answer cannot be derived from the repo or when the decision materially changes the implementation.
- Verify before declaring work done. Report what was checked and what was not.

## Engineering principles

- Use DRY where it removes real duplication, not as a pretext for speculative abstractions.
- Apply SOLID when it improves clarity, testability, or change safety.
- Use Gang of Four patterns only when they fit the problem naturally.
- Favor explicit control flow over clever expressions.
- Avoid ternaries when they reduce readability.
- Use bounded retries with exponential backoff and jitter for transient failures.
- Add circuit breakers around unreliable external calls, especially Bedrock, SES, and other network dependencies.
- Set bounded timeouts. Infinite retries and unbounded waits are bugs.

## AWS and cost guardrails

- Review cost impact before introducing new AWS services or runtime loops.
- Prefer low-cost defaults and pay-per-use services.
- Avoid NAT gateways, interface endpoints, ALBs, and other fixed-cost resources unless the plan explicitly requires them.
- Keep secrets out of code and out of committed `.tfvars` files.
- Every resource that supports CloudWatch Logs must use an explicit, identifiable log group with intentional naming and retention.
- Do not create paid custom dashboards without explicit user consent. Service-native or automatic dashboards are fine; user-billed custom dashboards are opt-in only.

## Repository conventions

- Follow the master execution plan and its round order.
- Use `terraform fmt`, `terraform validate`, and `terraform plan` as required verification gates.
- Keep Terraform modular, with reusable units under `infra/modules/`.
- Keep application code testable with interfaces at the boundaries.
- Use `README.md` as the canonical top-level project entrypoint.
- Keep a public copy of these guardrails in `public/instructions-general.md`.

## Memory log

- Keep a daily change log under `memory/`.
- File name format: `YYYY-MM-DD - Changes.md`.
- Record the round, summary, and verification outcome for each work day.
