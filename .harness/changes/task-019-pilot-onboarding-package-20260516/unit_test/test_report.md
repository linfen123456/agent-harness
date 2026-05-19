# Test Report

## Test Scope

Validated pilot onboarding checklist generation and Harness baseline integration.

## Test Cases

| Case | Result | Evidence |
| --- | --- | --- |
| Generate checklist in workspace | PASS | `.harness/runs/pilot-onboarding-checklist.md` written |
| Harness validation | PASS | Checked files 32, directories 10 |
| Write to `D:\tmp` | ENV_LIMIT | Permission denied in current sandbox |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\create-pilot-onboarding-checklist.ps1 -ProjectName sample-pilot -ProjectPath D:\tmp\sample-pilot -TechStack PowerShell -BuildCommand "powershell -File build.ps1" -TestCommand "powershell -File test.ps1" -Owner sample-owner -OutputPath .harness\runs\pilot-onboarding-checklist.md
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1 -Root D:\IdeaProjects\ai\agent-harness
```

## Results

PASS for workspace output and Harness validation.

## Coverage Notes

No external pilot project was modified.

