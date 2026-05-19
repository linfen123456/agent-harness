# Test Report

## Test Scope

- L1 always-on context loading.
- L2 phase-specific skill loading.
- L3 topic document loading.
- Sensitive path rejection.
- Token budget rejection.
- Dry Run and aggregate regression integration.

## Test Cases

| Case | Expected Result |
| --- | --- |
| Requirement analysis context | Loads `request-analysis` skill |
| Executing context | Loads `coding` skill and architecture L3 docs |
| Review contexts | Load `expert-review` skill |
| Sensitive path `.env` | Rejected |
| Token budget `1` | Rejected |
| Dry Run | Emits `context_loaded` event |
| Aggregate regression | PASS with context check included |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\context-loader.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\dry-run.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-027-dry-run
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-027-regression
```

## Results

- Context Loader self-test: PASS.
- Dry Run: PASS, 17 events.
- Aggregate regression: PASS, 19 checks, 0 failed.

## Coverage Notes

- No external context providers are used.
