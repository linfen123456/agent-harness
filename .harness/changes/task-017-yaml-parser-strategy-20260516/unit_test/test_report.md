# Test Report

## Test Scope

Validated ADR-backed YAML parser constraints, schema guard behavior and regression integration.

## Test Cases

| Case | Result | Evidence |
| --- | --- | --- |
| MCP registry schema | PASS | `.harness/mcp/registry.yaml` accepted |
| MCP policies schema | PASS | `.harness/mcp/policies.yaml` accepted |
| Eval rules schema | PASS | `.harness/evals/trajectory-rules/default-rules.yaml` accepted |
| Eval dataset schema | PASS | `.harness/evals/datasets/mvp-regression.yaml` accepted |
| Unsupported shape rejection | PASS | self-test rejects unsupported inline YAML shape |
| Aggregate regression | PASS | 12 checks, 0 failed |
| Harness validation | PASS | Checked files 29, directories 10 |

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\config-schema.ps1 -Command SelfTest -Root D:\IdeaProjects\ai\agent-harness
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-017-regression
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1 -Root D:\IdeaProjects\ai\agent-harness
```

## Results

PASS.

## Coverage Notes

The schema guard is not a general YAML compatibility test. It is a safety rail for the current constrained parser and template schema.

