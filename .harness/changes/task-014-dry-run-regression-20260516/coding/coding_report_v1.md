# Coding Report

## Summary

Added a repeatable MVP regression gate, `scripts/harness/regression-check.ps1`, and wired it into `scripts/validate-harness.ps1`.

## Files Changed

- `scripts/harness/regression-check.ps1`
- `scripts/validate-harness.ps1`
- `docs/planning/ai-development-progress-plan.md`
- `docs/planning/current-execution-plan.md`
- `.harness/changes/task-014-dry-run-regression-20260516/`

## Behavior Changes

- Regression checks now aggregate Dry Run, state machine, Tool Registry, sensitive path and Eval violation checks.
- Residual risks such as real MCP startup and cost accounting are represented explicitly as `RESIDUAL_RISK` rather than silently treated as complete.
- Baseline Harness validation now executes the regression check.

## Tests Added or Updated

- Added executable regression check script.
- Updated Harness validation to run regression check.

## Risks

- Regression check remains local and simulated for MCP/cost dimensions.
- `.harness/runs/` remains ignored; reports record run ids and command output rather than committing runtime traces.

## Verification

- `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-014-regression-final-v2`
- `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1`

