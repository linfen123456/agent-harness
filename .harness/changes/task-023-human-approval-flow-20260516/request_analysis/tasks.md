# Tasks

## Task 1: Implement local approval script

Acceptance:
- Supports request, approve, reject, status and self-test behavior.
- Persists approval JSON records under `.harness/runs/<run-id>/approvals/`.
- Produces a boolean approval state usable by Tool Registry checks.

Verification:
- Run `approval-flow.ps1 -Command SelfTest`.

Dependencies:
- Existing `tool-registry.ps1`.

## Task 2: Wire approval flow into regression and validation

Acceptance:
- Aggregate regression checks no approval, approved and rejected paths.
- Baseline validation requires and self-tests the new script.

Verification:
- Run aggregate regression and baseline validation.

Dependencies:
- Task 1.

## Task 3: Archive and document TASK-023

Acceptance:
- Change archive includes spec, tasks, reports, review and summary.
- Progress plans are updated.

Verification:
- Inspect changed paths and commit after validation passes.

Dependencies:
- Task 1 and Task 2.
