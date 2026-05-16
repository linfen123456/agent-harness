# Spec: TASK-022 Local Persistence Skeleton

## Objective

Add a local persistence skeleton for Task, Run, Tool Call and Cost records so the Hardening storage model can be exercised without external databases or services.

## Background

Phase 2 Hardening requires database-backed Task, Run, Tool Call and Cost storage. The repository currently has trace archive and cost summary scripts, but no local persistence layer that models these records as queryable entities. A local JSONL/JSON skeleton keeps the system self-contained while preserving a migration path to a real database.

## In Scope

- Add a PowerShell harness script that writes local persistence records under `.harness/runs/`.
- Support deterministic self-test data for tasks, runs, tool calls and cost records.
- Support summary/query output with counts and totals.
- Add the persistence self-test to aggregate regression and baseline validation.
- Update documentation index and task progress records.

## Out of Scope

- Real database integration.
- External CI, MCP server startup or network package downloads.
- Cross-project or production data ingestion.
- Reading secrets, `.env`, tokens or production connection strings.

## Impact Analysis

- New script: `scripts/harness/local-store.ps1`.
- Updated validation scripts: `scripts/harness/regression-check.ps1`, `scripts/validate-harness.ps1`.
- New task archive: `.harness/changes/task-022-local-persistence-20260516/`.
- Runtime outputs remain under ignored `.harness/runs/`.

## Acceptance Criteria

- `local-store.ps1 -Command SelfTest` creates and queries task, run, tool call and cost records.
- Regression gate verifies persistence records are created and totals are queryable.
- Harness validation includes the new script and passes.
- No external services or network access are required.

## Risks

- JSONL is not a replacement for transactional database behavior.
- Local runtime artifacts are intentionally ignored by Git.
- Schema drift can occur until a formal database migration mechanism exists.

## Open Questions

- Real database choice remains deferred to a future ADR and implementation task.
