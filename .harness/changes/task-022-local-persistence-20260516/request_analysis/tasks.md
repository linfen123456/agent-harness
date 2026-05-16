# Tasks

## Task 1: Implement local persistence script

Acceptance:
- Supports `SelfTest`, `Seed` and `Summary` commands.
- Writes task, run, tool call and cost JSONL records under `.harness/runs/<run-id>/store/`.
- Rejects malformed or incomplete persisted records during summary.

Verification:
- Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\local-store.ps1 -Command SelfTest -Root .`.

Dependencies:
- Existing `cost-budget.ps1` policy.

## Task 2: Wire persistence into regression and validation

Acceptance:
- Aggregate regression includes a persistence check.
- Baseline validation requires and self-tests the new script.

Verification:
- Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root . -RunId task-022-regression`.
- Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1 -Root .`.

Dependencies:
- Task 1.

## Task 3: Archive and document the change

Acceptance:
- Change archive contains spec, tasks, coding report, review, test report, CI result, deployment report and summary.
- Documentation index references the new local persistence script.
- Progress documents mark TASK-022 complete after verification.

Verification:
- Inspect changed paths and run harness validation before commit.

Dependencies:
- Task 1 and Task 2.
