# Spec: TASK-014 Dry Run 和回归检查

## Objective

对 TASK-012/TASK-013 交付的 MVP 工程骨架执行完整 Dry Run、回归检查、质量门禁评审和交付归档，确认当前仓库可进入下一阶段。

## Background

TASK-013 已实现本地 MVP Harness 脚本，包括状态机、Tool Registry、MCP 配置读取、Eval 规则读取和 Dry Run。TASK-014 需要从交付视角验证这些能力，并将结果沉淀到 `.harness/changes/` 和进度计划。

## In Scope

- 执行 Dry Run。
- 执行 Harness 基线校验。
- 按 `docs/testing/regression-checklist.md` 完成适用于当前 MVP 的回归检查。
- 对未覆盖项标记残余风险或后续任务。
- 如发现缺陷，修复并重新验证。
- 补齐 TASK-014 归档材料。

## Out of Scope

- 不接入真实外部 CI。
- 不部署到 staging 或 prod。
- 不调用真实 MCP Server。
- 不访问生产资源、密钥、Token、Cookie 或 `.env`。

## Impact Analysis

- 影响 `docs/planning/` 进度状态。
- 影响 `.harness/changes/task-014-dry-run-regression-20260516/` 归档材料。
- 如发现低风险脚本缺陷，可能影响 `scripts/harness/` 或 `scripts/validate-harness.ps1`。

## Acceptance Criteria

- Dry Run 输出 `PASS`，且生成结构化事件文件。
- Harness 校验输出 `PASS`。
- 回归检查报告覆盖基础、状态机、工具治理、MCP、Eval、成本、安全和发布结论。
- 所有发现的 `MUST_FIX` 已修复或明确阻塞。
- TASK-014 状态更新为 `Done`，并记录验证结果。

## Risks

- 当前 MVP 是本地模拟验证，真实 MCP Server 启动、外部 CI 和成本统计只可标记为后续风险。
- `.harness/runs/` 被忽略，不作为提交产物；报告需记录命令输出和 run id。

## Open Questions

- 当前无需用户进一步确认；生产部署、真实外部 CI 和真实 MCP Server 接入均不在本轮范围内。

