# Coding Report

## Summary

Documented the MVP YAML parsing strategy and added a schema guard for current `.harness` YAML configuration files.

## Files Changed

- `docs/decisions/ADR-002-yaml-configuration-parsing-strategy.md`
- `docs/README.md`
- `scripts/harness/config-schema.ps1`
- `scripts/harness/regression-check.ps1`
- `scripts/validate-harness.ps1`
- `docs/planning/ai-development-progress-plan.md`
- `docs/planning/current-execution-plan.md`
- `.harness/changes/task-017-yaml-parser-strategy-20260516/`

## Behavior Changes

- Harness validation now checks current YAML config shape before accepting the repository as valid.
- Aggregate regression now includes a config schema check.
- ADR-002 records when constrained parsing is allowed and when to migrate to a formal YAML parser.

## Tests Added or Updated

- Added `config-schema.ps1 -Command SelfTest`.
- Added `config-schema.ps1 -Command Validate`.
- Updated regression check to include config schema validation.
- Updated baseline validation to run config schema self-test.

## Risks

- Schema checker is intentionally constrained and not a general YAML parser.
- Future config expansion still requires schema update or parser migration.

## Verification

- `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\config-schema.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness`
- `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-017-regression`
- `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1 -Root D:\IdeaProjects\ai\agent-harness`

