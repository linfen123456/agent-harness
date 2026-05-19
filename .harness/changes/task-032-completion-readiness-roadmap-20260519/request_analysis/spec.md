# TASK-032 Specification

## Goal

Use a multi-agent, multi-role delivery workflow to clarify whether Agent Harness is complete, formalize all remaining work, add a local completion readiness gate, update documentation, and commit the result.

## Scope

- Register TASK-032 in planning documents.
- Add a Phase 4 completion roadmap that separates local readiness from external blockers.
- Add a local PowerShell readiness check for completion decisions.
- Integrate the readiness check into baseline validation and regression checks.
- Record implementation, test, CI, deployment, and review evidence in the change archive.

## Non-Goals

- No external CI execution.
- No package installation or dependency migration.
- No real MCP process startup.
- No production deployment.
- No changes outside this repository.

## Acceptance Criteria

- The roadmap lists remaining tasks, owners, acceptance criteria, and verification methods.
- The readiness gate returns `BLOCKED_EXTERNAL` while TASK-021 remains unresolved.
- Baseline validation and regression checks include the new readiness gate.
- README, documentation index, and delivery checklist reference the completion roadmap.
- Change archive contains the required task artifacts.
- A git commit is created after validation passes.

## Risks

- Treating local skeleton readiness as production completion would hide release blockers.
- Adding a new gate could become brittle if it depends on external state.
- Parallel reviewers must remain read-only to avoid merge conflicts.
