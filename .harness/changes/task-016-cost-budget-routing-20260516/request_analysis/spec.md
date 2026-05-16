# Spec: TASK-016 成本统计、预算熔断和模型路由骨架

## Objective

补齐 TASK-014 标记的成本治理残余风险，实现本地可运行的成本统计、预算熔断和风险级模型路由骨架，并纳入回归质量门禁。

## Background

TASK-014 的回归结论中，成本统计、预算熔断和模型路由仍为 `RESIDUAL_RISK`。当前仓库已经具备状态机、工具治理、MCP 配置读取、Eval 规则读取、Dry Run 和聚合回归脚本。TASK-016 继续沿用本地 PowerShell 脚本形态，先实现可验证的最小成本治理模型。

## In Scope

- 新增本地成本预算脚本。
- 支持按模型调用记录输入/输出 token、工具结果 token、耗时和成本。
- 支持按任务预算上限进行熔断判断。
- 支持按风险等级选择模型策略。
- 将成本回归从 `RESIDUAL_RISK` 推进为本地 `PASS`。
- 更新回归检查、Harness 校验和 TASK-016 归档。

## Out of Scope

- 不接入真实模型 API。
- 不统计真实供应商账单。
- 不实现数据库持久化。
- 不实现运营看板。
- 不访问外部网络或生产资源。

## Impact Analysis

- 影响 `scripts/harness/` 本地运行脚本。
- 影响 `scripts/validate-harness.ps1` 和回归门禁。
- 影响进度计划和 TASK-016 归档材料。

## Acceptance Criteria

- 可以计算单任务模型 token、工具 token、总耗时和整数最小单位成本。
- 超预算任务返回熔断结果。
- 风险等级 `low`、`medium`、`high` 能路由到确定模型策略。
- 回归检查中成本项为 `PASS`。
- Harness 校验通过。

## Risks

- 成本单价为本地策略配置，不代表真实供应商账单。
- 该骨架不替代后续数据库化成本记录和运营看板。

## Open Questions

- 后续接入真实模型网关时，单价、币种和 token 统计口径需要单独 ADR 或配置治理。

