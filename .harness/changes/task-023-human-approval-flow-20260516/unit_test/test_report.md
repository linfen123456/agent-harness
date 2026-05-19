# Test Report

## Test Scope

- Approval request creation.
- Approval approve/reject decisions.
- Tool Registry behavior with and without approved status.
- Aggregate regression integration.

## Test Cases

| Case | Expected Result |
| --- | --- |
| `REQUESTED` approval for `shell_write` | Tool remains blocked with `approval_required` |
| `APPROVED` approval for `shell_write` | Tool is allowed |
| `REJECTED` approval for `shell_write` | Tool remains blocked with `approval_required` |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\approval-flow.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-023-regression
```

## Results

- Approval flow self-test: PASS.
- Aggregate regression: PASS, 15 checks, 0 failed.

## Coverage Notes

- Covers local policy behavior only.
- Does not cover real user identity, notifications or production approvals.
