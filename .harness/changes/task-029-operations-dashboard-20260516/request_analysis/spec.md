# TASK-029 Spec

## Goal

Provide a local operations dashboard summary that makes current harness status easy to inspect without external systems.

## Background

The repository now has task progress, change archives, local runs, regression gates and CI configuration. A small local summary script helps operators and future agents understand what is done, blocked and recently verified.

## Impact Scope

- `scripts/harness/operations-dashboard.ps1`
- `scripts/validate-harness.ps1`
- `scripts/harness/regression-check.ps1`
- Planning documents
- `.harness/changes/task-029-operations-dashboard-20260516/`

## Constraints

- Do not read secrets, `.env`, tokens, cookies or production connection strings.
- Do not call external services or install packages.
- Do not write runtime output outside ignored `.harness/runs/`.
- Keep the output structured JSON.

## Acceptance Criteria

- Dashboard summary reports total task count and status counts.
- Dashboard summary reports blocked tasks, including `TASK-021`.
- Dashboard summary reports recent change archives.
- Dashboard summary reports recent local runs when present.
- Self-test, aggregate regression and baseline validation pass.

## Risks

- The dashboard parses markdown tables, so malformed planning tables can reduce accuracy.
- Local run history is machine-local and ignored by Git.
