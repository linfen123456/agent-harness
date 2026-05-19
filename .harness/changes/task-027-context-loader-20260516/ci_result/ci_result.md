# CI Result

## Environment

Local PowerShell validation on `D:\IdeaProjects\ai\agent-harness`.

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-027-regression
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1 -Root D:\IdeaProjects\ai\agent-harness
```

## Result

- Aggregate regression: PASS, 19 checks, 0 failed.
- Harness validation: PASS, 39 files, 10 directories.

## Notes

- External CI remains blocked by missing CI access or equivalent user authorization.
