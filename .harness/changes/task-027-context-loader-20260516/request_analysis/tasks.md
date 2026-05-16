# Tasks

## Task 1: Implement Context Loader script

Acceptance:
- Supports `SelfTest` and `Load`.
- Loads L1/L2/L3 context with source metadata.
- Rejects sensitive paths and over-budget loads.

Verification:
- Run `context-loader.ps1 -Command SelfTest`.

Dependencies:
- Existing `.harness` rules and skills.

## Task 2: Wire Context Loader into gates

Acceptance:
- Aggregate regression includes context loader phase checks.
- Baseline validation requires and self-tests the script.

Verification:
- Run aggregate regression and baseline validation.

Dependencies:
- Task 1.

## Task 3: Archive and document TASK-027

Acceptance:
- Change archive contains spec, tasks, reports and summary.
- Docs and progress plans are updated.

Verification:
- Inspect changed paths before commit.

Dependencies:
- Task 1 and Task 2.
