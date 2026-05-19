# Test Report

## Test Scope

Verified local cost estimation, budget fuse, model routing and regression gate integration.

## Test Cases

| Case | Result | Evidence |
| --- | --- | --- |
| Low risk route | PASS | `low -> efficient-coding` |
| High risk route | PASS | `high -> frontier-review` |
| Total token calculation | PASS | 1000 + 500 + 250 = 1750 |
| Medium risk cost calculation | PASS | total cost 6250 micros |
| Budget within limit | PASS | returns `ALLOW` |
| Budget exceeded | PASS | returns `FUSE` |
| Negative token input | PASS | rejected by self-test |
| Aggregate regression | PASS | 11 checks, 0 failed |
| Harness validation | PASS | Checked files 28, directories 10 |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\cost-budget.ps1 -Command SelfTest
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-016-regression
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1 -Root D:\IdeaProjects\ai\agent-harness
```

## Results

PASS.

## Coverage Notes

This is a local policy model. It does not validate provider-side billing, live model API usage or dashboard aggregation.

