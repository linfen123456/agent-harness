# CI Result

## Command

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1
```

## Result

PASS

## Evidence

```text
Harness validation passed.
Checked root: D:\IdeaProjects\ai\agent-harness
Checked files: 26
Checked directories: 10
```

## Notes

This repository does not yet have an external CI pipeline. `scripts/validate-harness.ps1` is the current local quality gate.

