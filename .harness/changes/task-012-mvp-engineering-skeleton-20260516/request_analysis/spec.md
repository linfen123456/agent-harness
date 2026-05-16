# Spec: TASK-012 MVP 工程骨架规划

## Objective

为 Phase 2 MVP 明确工程骨架、实现顺序、模块边界、验收标准和验证方式，使 TASK-013 可以直接进入实现。

## Background

仓库已经完成 Phase 1 基线：`.harness` 模板、Agent 操作指南、规则、技能、MCP 配置、Eval 配置、校验脚本和进度治理。下一步需要规划一个最小可运行工程骨架，而不是直接建设完整平台。

## In Scope

- 规划状态机、Tool Registry、MCP 配置读取和 Eval 规则读取。
- 定义 TASK-013 的脚本结构、任务拆解和验收方式。
- 更新进度计划和当前执行计划。
- 生成变更归档记录。

## Out of Scope

- 不实现代码运行时。
- 不接入真实 MCP Server。
- 不新增外部依赖。
- 不执行生产、发布或外部系统写操作。

## Impact Analysis

- 影响 `docs/planning/` 下的规划文档和进度记录。
- 影响 `.harness/changes/` 下的 TASK-012 归档记录。
- 不影响现有脚本行为和运行时配置。

## Acceptance Criteria

- `docs/planning/mvp-engineering-skeleton-plan.md` 存在并覆盖核心模块。
- TASK-012 在进度计划和当前执行计划中完成状态更新。
- 变更目录包含 `summary.md`、`spec.md`、`tasks.md` 和评审记录。
- Harness 校验通过。

## Risks

- 计划过宽会导致 TASK-013 超出 MVP 范围。
- 计划过窄会导致 Dry Run 无法验证治理闭环。

## Open Questions

- TASK-013 是否允许引入 YAML 解析依赖，需要在实现前根据本地环境确认。

