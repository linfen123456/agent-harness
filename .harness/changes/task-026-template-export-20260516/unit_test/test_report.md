# Test Report

## Test Scope

- Template file discovery.
- Runtime/change archive exclusion.
- Manifest and copy plan generation.
- Aggregate regression integration.

## Test Cases

| Case | Expected Result |
| --- | --- |
| Template export self-test | PASS and required categories present |
| Aggregate regression | PASS with template export check included |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\export-harness-template.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-026-regression
```

## Results

- Template export self-test: PASS.
- Aggregate regression: PASS, 18 checks, 0 failed.

## Coverage Notes

- Does not copy files into a real target project.
