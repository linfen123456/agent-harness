# Spec: TASK-013 MVP 工程骨架实现

## Objective

实现 TASK-012 已批准的 MVP 工程骨架，提供本地可运行脚本用于验证状态机、Tool Registry、MCP 配置读取、Eval 规则读取和 Dry Run 审计链路。

## Background

Phase 1 已完成仓库治理基线。TASK-012 已明确 TASK-013 的脚本形态、模块边界和验收方式。当前任务进入实现阶段，目标是先用本仓库内 PowerShell 脚本验证核心治理模型，不引入数据库、外部服务或生产写操作。

## In Scope

- 新增 `scripts/harness/` 下的状态机、工具治理、MCP 配置、Eval 规则和 Dry Run 脚本。
- 生成 `.harness/runs/<run-id>/events.jsonl` 审计事件。
- 接入 `scripts/validate-harness.ps1` 基线校验。
- 更新 TASK-013 归档报告、进度计划和当前执行计划。

## Out of Scope

- 不实现真实多 Agent 调度。
- 不调用真实 MCP Server。
- 不执行外部网络访问。
- 不引入新的第三方依赖。
- 不执行生产发布、数据库写入或高风险外部工具。

## Impact Analysis

- 影响 `scripts/` 下的本地校验和 Dry Run 能力。
- 影响 `.harness/changes/` 下 TASK-013 归档记录。
- 影响 `docs/planning/` 进度计划。
- 不改变现有 `.harness/mcp/` 和 `.harness/evals/` 配置语义。

## Acceptance Criteria

- 状态机主路径能从 `CREATED` 到 `DONE`，非法转换被拒绝。
- Tool Registry 能拒绝未注册工具、越权 Agent、高风险无审批和敏感路径。
- MCP 配置读取能解析 `chrome-devtools` 与 `playwright` 的白名单工具。
- Eval 规则读取能识别重复工具调用、Reviewer 写工具、CI 0 测试和高风险无审批。
- Dry Run 能生成结构化 JSONL 审计事件并输出 `PASS`。
- `scripts/validate-harness.ps1` 通过。

## Risks

- PowerShell 原生无 YAML 解析器，MVP 需要实现受限 YAML 解析并明确 schema 约束。
- Dry Run 是本地模拟验证，不能替代后续 TASK-014 的完整回归。

## Open Questions

- 是否在后续 Hardening 阶段引入正式 YAML 解析依赖，由后续 ADR 或实现任务决定。

