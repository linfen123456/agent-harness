# ADR-001: Use Layered Agent Harness with Project-Level `.harness`

## Status

Accepted

## Date

2026-05-16

## Context

企业级 Agent 落地需要同时解决两个问题：

- 平台层：多 Agent 编排、工具治理、MCP 接入、记忆、评估、成本和可观测。
- 项目层：业务规则、编码规范、流程约束、历史变更和评估数据沉淀。

如果只做平台层，Agent 缺少项目语义和隐性知识。如果只做项目文档，缺少统一的运行时治理和安全边界。

## Decision

采用双层架构：

- 平台 Agent Harness：提供通用运行时能力。
- 项目 `.harness/`：承载项目级 Rules、Skills、Wiki、Changes、MCP 配置和 Eval 数据。

平台负责“怎么安全可靠地运行 Agent”，项目 `.harness` 负责“在这个项目里 Agent 应该如何工作”。

## Alternatives Considered

### 单 Prompt / 单 AGENTS.md

优点：

- 实现简单。
- 适合小项目或短期试验。

缺点：

- 上下文膨胀。
- 难以做工具权限和审计。
- 难以沉淀可执行流程。

结论：不适合企业级长期使用。

### 只使用现成 Agent Framework

优点：

- 快速搭建多 Agent 流程。
- 生态成熟。

缺点：

- Framework 不是完整生产治理方案。
- 工具权限、审计、成本、评估仍需自建。

结论：可以作为实现组件，但不能替代 Harness 架构。

### 完全平台化，不在项目中放 `.harness`

优点：

- 平台集中治理。
- 项目目录更干净。

缺点：

- 项目知识离代码太远。
- Agent 不容易读取真实约束。
- 规则和代码演进不同步。

结论：不采用。

## Consequences

正面影响：

- 项目知识与代码同仓库演进。
- 平台能力可跨项目复用。
- Agent 上下文可分层加载。
- 质量门禁和审计可以统一实现。

代价：

- 初期需要编写较多规则和模板。
- 需要治理 `.harness` 文档质量。
- 平台和项目模板需要版本管理。

## Follow-up

- 建立 `.harness` 模板初始化工具。
- 建立项目接入检查清单。
- 建立 Rules / Skills / Eval 的版本管理策略。

