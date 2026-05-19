# Test Report

## Test Scope

- Eval dataset case uniqueness.
- Required MVP and Hardening case coverage.
- Deterministic rule violation hits.
- Aggregate regression integration.

## Test Cases

| Case | Expected Result |
| --- | --- |
| Eval Pipeline self-test | PASS with at least 10 cases and 4 required findings |
| Config schema validation | PASS for updated dataset |
| Aggregate regression | PASS with Eval Pipeline check included |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\eval-pipeline.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\config-schema.ps1 -Command Validate -Root D:\IdeaProjects\ai\agent-harness
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-025-regression
```

## Results

- Eval Pipeline self-test: PASS.
- Config schema validation: PASS.
- Aggregate regression: PASS, 17 checks, 0 failed.

## Coverage Notes

- Semantic quality judging remains future work.
