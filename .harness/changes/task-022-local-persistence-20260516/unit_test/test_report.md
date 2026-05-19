# Test Report

## Test Scope

- Local store record creation.
- Required field validation.
- Task/Run/Tool Call/Cost relationship integrity.
- Repeated seed idempotency.
- Aggregate regression integration.

## Test Cases

| Case | Expected Result |
| --- | --- |
| Local store self-test | PASS and deterministic record counts |
| Aggregate regression persistence check | PASS with one task, one run, two tool calls and one cost record |
| Baseline validation | PASS after local store is included |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\local-store.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-022-regression
```

## Results

- Local store self-test: PASS.
- Aggregate regression: PASS, 14 checks, 0 failed.

## Coverage Notes

- Covers local persistence integrity and idempotency.
- Does not cover real database locking, migration or external CI behavior.
