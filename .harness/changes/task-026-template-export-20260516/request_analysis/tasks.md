# Tasks

## Task 1: Implement template export script

Acceptance:
- Generates manifest JSON and copy plan Markdown under `.harness/runs/<run-id>/template-export/`.
- Excludes `.harness/runs/` and `.harness/changes/`.
- Self-test verifies required template categories are present.

Verification:
- Run `export-harness-template.ps1 -Command SelfTest`.

Dependencies:
- Existing `.harness/` template.

## Task 2: Wire export into gates

Acceptance:
- Aggregate regression includes template export check.
- Baseline validation requires and self-tests the script.

Verification:
- Run aggregate regression and baseline validation.

Dependencies:
- Task 1.

## Task 3: Archive and document TASK-026

Acceptance:
- Change archive contains spec, tasks, reports and summary.
- Progress plans are updated.

Verification:
- Inspect changed paths before commit.

Dependencies:
- Task 1 and Task 2.
