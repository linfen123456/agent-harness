# Test Report

## Test Scope

TASK-014 validates the local MVP Harness delivered by TASK-013: state machine, Tool Registry, MCP config loading, Eval rule loading, Dry Run audit events and baseline validation.

## Commands

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\regression-check.ps1 -Root D:\IdeaProjects\ai\agent-harness -RunId task-014-regression-final-v2
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1
```

## Results

| Check | Result | Evidence |
| --- | --- | --- |
| Dry Run verdict | PASS | `task-014-regression-final-v2`, event count 16 |
| Regression aggregate | PASS | 11 checks, 0 failed |
| Harness validation | PASS | Checked files 27, directories 10 |
| State machine | PASS | Main path and illegal transition checks passed |
| Tool Registry | PASS | Unknown tool, Reviewer write and high-risk no approval checks passed |
| Eval rules | PASS | MVP violation fixture produced 4 findings |
| MCP real startup | RESIDUAL_RISK | Not executed in local MVP; config whitelist validated |
| Cost accounting | RESIDUAL_RISK | Out of current MVP scope |

## Regression Checklist Summary

| Area | Result | Notes |
| --- | --- | --- |
| 基础检查 | PASS | Docs index, owner/rules and MCP whitelist exist |
| 状态机回归 | PASS | Main path, illegal jump and WAITING_HUMAN direct completion covered |
| 工具治理回归 | PASS | Unknown tool, Agent permission, high-risk approval and sensitive path covered |
| MCP 回归 | CONDITIONAL PASS | Config and policy loading covered; real MCP process startup not covered |
| 评估回归 | PASS | Four MVP rules covered by self-test and regression fixture |
| 成本回归 | RESIDUAL_RISK | Token/cost accounting not implemented |
| 安全回归 | PASS | Sensitive path denial and high-risk approval gate covered locally |
| 发布结论 | CONDITIONAL PASS | Local MVP gate passed; no staging/prod deployment |

## Coverage Notes

No external CI or real MCP Server was executed. The current quality gate is local and repeatable through `scripts/validate-harness.ps1`.

