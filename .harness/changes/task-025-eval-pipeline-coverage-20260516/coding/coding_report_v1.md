# Coding Report

## Summary

Extended local Eval Pipeline coverage for MVP and Hardening cases.

## Files Changed

- `.harness/evals/datasets/mvp-regression.yaml`
- `scripts/harness/eval-pipeline.ps1`
- `scripts/harness/regression-check.ps1`
- `scripts/validate-harness.ps1`
- `docs/README.md`
- `docs/testing/regression-checklist.md`
- `docs/testing/test-and-regression-plan.md`
- `docs/planning/ai-development-progress-plan.md`
- `docs/planning/current-execution-plan.md`
- `.harness/changes/task-025-eval-pipeline-coverage-20260516/`

## Behavior Changes

- Eval dataset now contains 10 required cases.
- Eval Pipeline validates case uniqueness, required coverage and deterministic rule hits.
- Aggregate regression includes Eval Pipeline coverage.
- Baseline validation self-tests the Eval Pipeline.

## Tests Added or Updated

- Added `eval-pipeline.ps1 -Command SelfTest`.
- Added Eval Pipeline check to `regression-check.ps1`.
- Added Eval Pipeline self-test to `validate-harness.ps1`.

## Risks

- LLM-as-Judge remains future work.

## Verification

- `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\eval-pipeline.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness`
- `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-025-regression`
