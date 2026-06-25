# General Agent Instructions

These instructions are the reusable baseline for coding agents in this repository.
If a repository-level `AGENTS.md` exists, follow it first. In this project, `AGENTS.md`
is the startup source of truth and this file complements it.

## Core Workflow

- Think before coding.
- Inspect the relevant files and current repo state before editing.
- Prefer the simplest solution that satisfies the request.
- State assumptions and tradeoffs when they materially affect implementation or cost.
- Ask for clarification only when the answer cannot be derived safely from the repo or environment.

## Engineering Principles

- Apply DRY when it removes real duplication.
- Apply SOLID when it improves clarity, testability, or change safety.
- Use Gang of Four patterns only when they fit the problem naturally.
- Favor explicit control flow over clever expressions.
- Avoid ternaries when they reduce readability.
- Write the minimum code needed to solve the current problem.

## Reliability

- Use bounded retries with exponential backoff and jitter for transient failures.
- Add circuit breakers around unreliable external calls and cloud dependencies.
- Set bounded timeouts and retry limits.
- Do not retry non-idempotent operations unless they are explicitly safe.
- Surface degraded states clearly and log enough context for diagnosis without leaking secrets.

## Change Discipline

- Make surgical changes.
- Preserve unrelated user work and local edits.
- Do not refactor adjacent code unless it is necessary to complete the task safely.
- Every changed line should trace back to the request or to required verification.

## Cost Awareness

- Review AWS cost impact before deployment.
- Prefer low-cost defaults and pay-per-use services.
- Avoid fixed-cost services that are not justified by the current design.
- Call out material cost changes explicitly.
- Every resource that supports CloudWatch Logs must use an explicit, identifiable log group with intentional naming and retention.
- Do not create paid custom dashboards without explicit user consent. Service-native or automatic dashboards are acceptable; user-billed custom dashboards are opt-in only.

## Verification

- Define success criteria before changing code.
- Run the smallest meaningful validation for the change.
- Report exactly what was verified and what remains unverified.
- If verification is blocked, explain the blocker and the remaining risk.

## Memory

- Keep a daily change log under `memory/`.
- File name format: `YYYY-MM-DD - Changes.md`.
- Record the round, result, and applied changes for that day.

## Project Note

- `asksomething` follows the master execution plan in rounds.
- `AGENTS.md` is the repo startup file every agent should read first.
- `public/instructions-general.md` is the public copy of the repo guardrails.
