# Tasks

## Task 1: Extend Eval dataset

Acceptance:
- Add cases for persistence, approval, MCP readiness, YAML parser readiness and cost budget fuse.
- Existing constrained YAML schema remains valid.

Verification:
- Run config schema and Eval Pipeline self-tests.

Dependencies:
- Existing Eval dataset format.

## Task 2: Implement Eval Pipeline script

Acceptance:
- Validates required case IDs and unique IDs.
- Validates deterministic rules catch known violation events.
- Returns pass/fail summary.

Verification:
- Run `eval-pipeline.ps1 -Command SelfTest`.

Dependencies:
- Existing `eval-rules.ps1`.

## Task 3: Wire pipeline into gates and archive

Acceptance:
- Aggregate regression includes Eval Pipeline coverage.
- Baseline validation requires and self-tests the pipeline script.
- TASK-025 archive and progress plans are complete.

Verification:
- Run aggregate regression and baseline validation.

Dependencies:
- Task 1 and Task 2.
