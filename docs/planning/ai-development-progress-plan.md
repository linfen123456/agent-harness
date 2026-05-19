# AI 开发进度计划

## 计划说明

本文档是当前仓库的 AI 开发总进度计划，作为所有后续执行任务的进度事实来源。任何开发、文档、测试、回归、提交任务开始前，都必须在本文档或 `current-execution-plan.md` 中登记。

时间口径：Asia/Shanghai，本地时间，格式 `YYYY-MM-DD HH:mm`。

## 状态定义

| 状态 | 含义 |
| --- | --- |
| Pending | 尚未开始 |
| In Progress | 正在执行 |
| Done | 已完成 |
| Blocked | 阻塞，等待外部输入或条件 |

## 总体阶段

| 阶段 | 目标 | 状态 | 开始时间 | 完成时间 |
| --- | --- | --- | --- | --- |
| Phase 0 | 资料分析、技术调研、方案设计、文档体系和模板建设 | Done | 2026-05-16 13:00 | 2026-05-16 14:16 |
| Phase 1 | 仓库基线、进度治理、README、校验脚本、示例变更、初始提交 | Done | 2026-05-16 14:16 | 2026-05-16 14:21 |
| Phase 2 | MVP 工程骨架：状态机、Tool Registry、MCP 配置读取、Eval 规则读取 | Done | 2026-05-16 14:50 | 2026-05-16 15:03 |
| Phase 3 | Dry Run、测试回归、质量门禁、运营看板和多项目推广准备 | Done | 2026-05-16 15:17 | 2026-05-16 15:22 |
| Phase 4 | Hardening：本地持久化、依赖策略、权限审批、Eval Pipeline 和外部验证准备 | In Progress | 2026-05-16 16:03 |  |

## 全量任务计划

| ID | 任务 | 阶段 | 优先级 | 状态 | 开始时间 | 完成时间 | 产物/记录 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TASK-000 | 原始资料分析与企业级总方案 | Phase 0 | P0 | Done | 2026-05-16 13:00 | 2026-05-16 13:17 | `docs/agent-harness-implementation-guide.md` |
| TASK-001 | 问题分析、技术调研、需求规格、概要/详细设计 | Phase 0 | P0 | Done | 2026-05-16 13:17 | 2026-05-16 13:23 | `docs/analysis/`, `docs/architecture/`, `docs/planning/requirements-spec.md` |
| TASK-002 | 执行计划、任务拆解、测试回归、上线运营、ADR | Phase 0 | P0 | Done | 2026-05-16 13:23 | 2026-05-16 13:24 | `docs/planning/`, `docs/testing/`, `docs/operations/`, `docs/decisions/` |
| TASK-003 | 创建项目级 `.harness` 模板 | Phase 0 | P0 | Done | 2026-05-16 13:24 | 2026-05-16 13:25 | `.harness/` |
| TASK-004 | 初始化 Git 仓库并创建 `.gitignore` | Phase 1 | P0 | Done | 2026-05-16 13:25 | 2026-05-16 13:30 | `.git/`, `.gitignore` |
| TASK-005 | 创建 AI 开发进度计划文档 | Phase 1 | P0 | Done | 2026-05-16 14:16 | 2026-05-16 14:17 | `docs/planning/ai-development-progress-plan.md` |
| TASK-006 | 创建当前执行任务计划文档 | Phase 1 | P0 | Done | 2026-05-16 14:16 | 2026-05-16 14:17 | `docs/planning/current-execution-plan.md` |
| TASK-007 | 创建根目录 README | Phase 1 | P0 | Done | 2026-05-16 14:17 | 2026-05-16 14:18 | `README.md` |
| TASK-008 | 创建 Harness 完整性校验脚本 | Phase 1 | P0 | Done | 2026-05-16 14:18 | 2026-05-16 14:18 | `scripts/validate-harness.ps1` |
| TASK-009 | 创建示例 Changes 变更目录 | Phase 1 | P0 | Done | 2026-05-16 14:18 | 2026-05-16 14:19 | `.harness/changes/example-agent-harness-init-20260516/` |
| TASK-010 | 执行完整性校验并更新任务状态 | Phase 1 | P0 | Done | 2026-05-16 14:19 | 2026-05-16 14:20 | `scripts/validate-harness.ps1` 校验通过 |
| TASK-011 | 创建初始 Git 提交 | Phase 1 | P0 | Done | 2026-05-16 14:20 | 2026-05-16 14:21 | Commit `0053b33` |
| TASK-012 | 规划 MVP 工程骨架 | Phase 2 | P1 | Done | 2026-05-16 14:50 | 2026-05-16 14:53 | `docs/planning/mvp-engineering-skeleton-plan.md`，变更归档 `.harness/changes/task-012-mvp-engineering-skeleton-20260516/` |
| TASK-013 | 实现 MVP 工程骨架 | Phase 2 | P1 | Done | 2026-05-16 14:56 | 2026-05-16 15:03 | `scripts/harness/`，Dry Run PASS，Harness 校验通过 |
| TASK-014 | 执行 Dry Run 和回归检查 | Phase 3 | P1 | Done | 2026-05-16 15:17 | 2026-05-16 15:22 | Dry Run PASS，回归检查 PASS，Harness 校验通过 |
| TASK-015 | 创建仓库级 AGENTS.md 指令文档 | Phase 1 | P0 | Done | 2026-05-16 14:28 | 2026-05-16 14:29 | `AGENTS.md`，校验通过 |
| TASK-016 | 实现成本统计、预算熔断和模型路由骨架 | Phase 3 | P1 | Done | 2026-05-16 15:29 | 2026-05-16 15:32 | `scripts/harness/cost-budget.ps1`，回归检查 PASS，Harness 校验通过 |
| TASK-017 | 固化 YAML 配置解析策略 | Phase 3 | P1 | Done | 2026-05-16 15:36 | 2026-05-16 15:40 | `docs/decisions/ADR-002-yaml-configuration-parsing-strategy.md`，schema 检查 PASS |
| TASK-018 | 实现本地 Trace 和成本记录归档骨架 | Phase 3 | P1 | Done | 2026-05-16 15:42 | 2026-05-16 15:46 | `scripts/harness/trace-archive.ps1`，Trace summary PASS |
| TASK-019 | 准备试点项目接入包 | Phase 3 | P1 | Done | 2026-05-16 15:48 | 2026-05-16 15:52 | `scripts/create-pilot-onboarding-checklist.ps1`，试点接入指南 |
| TASK-020 | 固化 MCP Server readiness 预检 | Phase 3 | P1 | Done | 2026-05-16 15:54 | 2026-05-16 15:57 | `scripts/harness/mcp-readiness.ps1`，真实启动阻塞条件已记录 |
| TASK-021 | 执行试点接入与 MCP/CI 验证 | Phase 3 | P1 | Done | 2026-05-16 15:59 | 2026-05-19 19:10 | 模拟/本地等价测试通过；test_level=`SIMULATED_LOCAL_EQUIVALENT`；真实外部试点、真实 MCP 启动和远端 CI 未覆盖 |
| TASK-022 | 实现本地 Task/Run/Tool/Cost 持久化骨架 | Phase 4 | P1 | Done | 2026-05-16 16:03 | 2026-05-16 16:10 | `scripts/harness/local-store.ps1`，ADR-003，回归检查 PASS 14/0 |
| TASK-023 | 实现本地 Human-in-the-Loop 审批流骨架 | Phase 4 | P1 | Done | 2026-05-16 16:09 | 2026-05-16 16:16 | `scripts/harness/approval-flow.ps1`，回归检查 PASS 15/0 |
| TASK-024 | 固化正式 YAML parser 迁移 readiness 评估 | Phase 4 | P1 | Done | 2026-05-16 16:17 | 2026-05-16 16:22 | `scripts/harness/yaml-parser-readiness.ps1`，回归检查 PASS 16/0 |
| TASK-025 | 增强本地 Eval Pipeline 覆盖 | Phase 4 | P1 | Done | 2026-05-16 16:23 | 2026-05-16 16:29 | `scripts/harness/eval-pipeline.ps1`，Eval cases 10，回归检查 PASS 17/0 |
| TASK-026 | 准备多项目 Harness 模板导出骨架 | Phase 4 | P1 | Done | 2026-05-16 16:30 | 2026-05-16 16:36 | `scripts/export-harness-template.ps1`，模板文件 13，回归检查 PASS 18/0 |
| TASK-027 | 实现本地 Context Loader 骨架 | Phase 4 | P1 | Done | 2026-05-16 18:05 | 2026-05-16 18:14 | `scripts/harness/context-loader.ps1`，Dry Run 17 events，回归检查 PASS 19/0 |
| TASK-028 | 添加仓库级 Harness CI 工作流 | Phase 4 | P1 | Done | 2026-05-16 18:40 | 2026-05-16 18:47 | `.github/workflows/harness-validation.yml`；回归检查 PASS 20/0；Harness 校验通过 Checked files 40 |
| TASK-029 | 添加本地运营摘要看板 | Phase 4 | P1 | Done | 2026-05-16 19:18 | 2026-05-16 19:24 | `scripts/harness/operations-dashboard.ps1`；回归检查 PASS 21/0；Harness 校验通过 Checked files 41 |
| TASK-030 | 审查 `knowledge-base-platform-v2` 架构与运维文档 | Phase 4 | P1 | Done | 2026-05-17 05:20 | 2026-05-17 05:27 | `docs/architecture/` 与 `docs/operations/` 评审完成，已形成按严重级别排序的整改建议 |
| TASK-031 | 整理未提交内容并统一项目名称为 Agent Harness | Phase 4 | P1 | Done | 2026-05-19 17:50 | 2026-05-19 17:56 | 已补充 `.gitignore`、统一项目命名、归档 TASK-031；Harness 校验通过 Checked files 41 |
| TASK-032 | Multi-role completion readiness roadmap and local gate | Phase 4 | P1 | Done | 2026-05-19 18:43 | 2026-05-19 18:57 | Added Phase 4 completion roadmap, local readiness gate, validation/regression integration, and multi-role review archive; validation PASS 43 files, regression PASS 22/0 |
| TASK-042 | TASK-021 simulated pilot MCP/CI validation | Phase 4 | P1 | Done | 2026-05-19 19:06 | 2026-05-19 19:13 | TASK-021 simulated/local-equivalent validation PASS; test_level=`SIMULATED_LOCAL_EQUIVALENT`; validation PASS 44 files; regression PASS 23/0 |

## 维护规则

- 任务开始时必须将状态改为 `In Progress` 并写入开始时间。
- 任务完成时必须将状态改为 `Done` 并写入完成时间。
- 阻塞时必须将状态改为 `Blocked`，并在当前执行计划中记录阻塞原因。
- 每次 Git 提交前必须确认本文档和 `current-execution-plan.md` 已更新。
