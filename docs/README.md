# Agent Harness Documentation

本目录是一套企业级 Agent Harness 从方案到落地的完整文档集，覆盖分析、技术调研、概要设计、实施计划、测试回归、上线运营和架构决策。

## 文档导航

| 文档 | 用途 |
| --- | --- |
| [Agent 操作指南](../AGENTS.md) | 仓库级 AI Agent 必读规则、进度维护、Git 和安全边界 |
| [总方案](agent-harness-implementation-guide.md) | 两篇文章的综合解读和企业级落地总览 |
| [问题分析与目标](analysis/problem-analysis.md) | 明确为什么要建设 Agent Harness、解决哪些问题 |
| [技术调研](analysis/technical-research.md) | 对 Harness、MCP、Agent 编排、评估和可观测方案做技术选型 |
| [需求规格说明](planning/requirements-spec.md) | 定义系统目标、用户角色、范围、非功能要求和验收标准 |
| [概要设计](architecture/high-level-design.md) | 定义系统分层、核心模块、数据流和部署视图 |
| [详细设计](architecture/detailed-design.md) | 定义模块接口、状态机、Tool Registry、MCP Gateway、记忆与评估设计 |
| [执行计划](planning/execution-plan.md) | 按阶段推进 MVP、Hardening、Scale 的建设工作 |
| [开发任务清单](planning/development-task-breakdown.md) | 可直接分配给工程师或 Agent 的任务拆解 |
| [MVP 工程骨架计划](planning/mvp-engineering-skeleton-plan.md) | 定义状态机、Tool Registry、MCP 配置读取、Eval 规则读取和 Dry Run 的 Phase 2 实施边界 |
| [实施 Runbook](planning/implementation-runbook.md) | 从试点项目选择到完成第一条闭环的操作步骤 |
| [试点项目接入指南](planning/pilot-project-onboarding-guide.md) | 定义如何生成接入清单并把当前 Harness 接入真实低风险试点项目 |
| [Phase 4 Completion Roadmap](planning/phase-4-completion-roadmap.md) | Defines local completion status, external blockers, remaining backlog, and release readiness gates. |
| [测试与回归方案](testing/test-and-regression-plan.md) | 单测、集成、轨迹评估、回归和验收策略 |
| [回归检查清单](testing/regression-checklist.md) | 发布前和变更后的逐项检查清单 |
| [上线与运营方案](operations/release-and-operations-plan.md) | 上线、灰度、监控、成本、审计和持续运营 |
| [项目交付推进清单](planning/project-delivery-checklist.md) | 当前产物状态、启动条件、完成条件和项目接入检查 |
| [ADR-001](decisions/ADR-001-agent-harness-architecture.md) | 记录采用分层 Harness + 项目 `.harness` 双层架构的决策 |
| [ADR-002](decisions/ADR-002-yaml-configuration-parsing-strategy.md) | 记录 MVP 阶段受限 YAML 解析、schema 检查和后续迁移策略 |
| [ADR-003](decisions/ADR-003-local-persistence-strategy.md) | 记录 Hardening 本地 JSONL 持久化骨架和数据库迁移触发条件 |

## 推荐执行顺序

1. 先阅读总方案、问题分析和需求规格，确认目标与边界。
2. 基于技术调研和概要设计确定技术栈。
3. 按执行计划完成 Phase 1 MVP。
4. 使用测试与回归方案建立质量门禁。
5. 进入 Hardening 和 Scale 阶段前，补齐运营治理和 ADR。

## 当前交付物

- 文档体系：`docs/`
- 项目 Harness 模板：`.harness/`
- MCP 配置模板：`.harness/mcp/`
- 评估规则模板：`.harness/evals/`
- 本地 Harness 自动化脚本：`scripts/harness/`，包括状态机、Tool Registry、Context Loader、Eval、Eval Pipeline、成本预算、Trace 归档、MCP readiness、本地持久化骨架、Human-in-the-Loop 审批流和 YAML parser readiness
- TASK-021 模拟/本地等价验证脚本：`scripts/harness/pilot-simulation-validation.ps1`，输出 `test_level=SIMULATED_LOCAL_EQUIVALENT`
- 多项目模板化辅助脚本：`scripts/export-harness-template.ps1`
