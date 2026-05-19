# Test Report

## Test Scope

Validated local Trace archive summary generation and regression integration.

## Test Cases

| Case | Result | Evidence |
| --- | --- | --- |
| Archive creates summary | PASS | `summary.json` generated |
| Archive reads Dry Run events | PASS | event count 16 |
| Archive includes cost | PASS | total cost 6250 micros |
| Archive verdict | PASS | archive verdict `PASS` |
| Aggregate regression | PASS | 13 checks, 0 failed |
| Harness validation | PASS | Checked files 30, directories 10 |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\trace-archive.ps1 -Command Archive -Root D:\IdeaProjects\ai\agent-harness -RunId task-018-archive
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-018-regression-fixed
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1 -Root D:\IdeaProjects\ai\agent-harness
```

## Results

PASS.

## Coverage Notes

This verifies local JSON summary creation. It does not implement database persistence or external Trace export.

