# Tasks

## Task 1: Implement YAML parser readiness script

Acceptance:
- Reports constrained parser coverage.
- Reports formal parser migration blockers.
- Self-test verifies valid current config and not-ready migration status.

Verification:
- Run `yaml-parser-readiness.ps1 -Command SelfTest`.

Dependencies:
- Existing `config-schema.ps1`.

## Task 2: Add readiness to regression and validation

Acceptance:
- Aggregate regression includes YAML parser readiness.
- Baseline validation requires and self-tests the script.

Verification:
- Run aggregate regression and baseline validation.

Dependencies:
- Task 1.

## Task 3: Archive and document TASK-024

Acceptance:
- Change archive contains spec, tasks, reports and summary.
- Progress plans are updated.

Verification:
- Inspect changed paths before commit.

Dependencies:
- Task 1 and Task 2.
