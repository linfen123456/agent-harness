# Spec: TASK-018 本地 Trace 和成本记录归档骨架

## Objective

实现本地 Trace 和成本记录归档脚本，把 Dry Run 事件 JSONL 与成本估算汇总为可审计 summary，为后续数据库化 Task/Run/Tool Call/Cost 做准备。

## Background

TASK-013 已生成 `.harness/runs/<run-id>/events.jsonl`，TASK-016 已提供成本预算估算，TASK-017 已加固配置解析策略。当前缺口是运行事件和成本估算还没有统一归档摘要，不利于后续审计、复盘和迁移到数据库。

## In Scope

- 新增本地归档脚本，读取 run events 并生成 `summary.json`。
- 汇总事件数、状态转换数、工具调用数、Eval 结果、CI 结果、运行结论。
- 汇总本地成本估算和预算决策。
- 接入聚合回归和 Harness 校验。

## Out of Scope

- 不实现数据库持久化。
- 不接入外部 Trace 后端。
- 不读取 `.env` 或生产数据。
- 不上传或发送归档结果。

## Impact Analysis

- 影响 `scripts/harness/`。
- 影响 `scripts/validate-harness.ps1` 和回归门禁。
- 影响 TASK-018 归档和进度计划。

## Acceptance Criteria

- 归档脚本能运行 Dry Run 或读取指定 run events。
- 生成 summary JSON，包含 trace、event、tool、eval、ci 和 cost 摘要。
- 回归检查包含归档检查且为 `PASS`。
- Harness 校验通过。

## Risks

- 当前 summary 是文件归档，不是不可变数据库审计日志。
- `.harness/runs/` 被 Git 忽略，提交只记录脚本和报告证据。

## Open Questions

- 后续数据库表结构和 Trace 后端选型需在 Hardening 阶段单独设计。

