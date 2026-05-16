# Spec: TASK-023 Human Approval Flow Skeleton

## Objective

Add a local Human-in-the-Loop approval flow skeleton for high-risk tool calls.

## Background

The Tool Registry already marks `shell_write` as high risk and returns `approval_required` when no approval is present. The repository does not yet have an auditable approval request and decision model that can be regression-tested locally.

## In Scope

- Add a local approval script for request, approve, reject, status and self-test commands.
- Persist approval records under `.harness/runs/<run-id>/approvals/`.
- Validate that high-risk tools remain blocked without approval and are allowed after approval.
- Validate that rejected approval records do not allow execution.
- Add approval checks to regression and baseline validation.

## Out of Scope

- Executing real high-risk shell commands.
- External notification, ticketing or workflow integrations.
- Production approvals or identity-provider integration.
- Bypassing existing user confirmation requirements.

## Impact Analysis

- New script: `scripts/harness/approval-flow.ps1`.
- Updated scripts: `scripts/harness/regression-check.ps1`, `scripts/validate-harness.ps1`.
- Updated docs and TASK-023 change archive.

## Acceptance Criteria

- High-risk tool call without approval is rejected.
- Approved request makes the same high-risk tool call allowed.
- Rejected request keeps the same high-risk tool call blocked.
- Approval records include task, run, tool, agent, risk, status and timestamps.
- Regression and baseline validation pass.

## Risks

- Local approvals are not real identity-backed approvals.
- Future production approval flow must integrate authenticated approvers and immutable audit storage.

## Open Questions

- Real approval channel and approver identity source remain deferred until a pilot environment exists.
