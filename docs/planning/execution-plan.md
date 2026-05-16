# 执行计划

## 总体节奏

采用三阶段推进：

```text
Phase 1 MVP       2-3 周
Phase 2 Hardening 4-6 周
Phase 3 Scale     6-12 周
```

每个阶段都必须产出可运行系统、可验证指标和可复盘文档。

## Phase 0：准备与调研

目标：明确试点项目、技术栈和组织协作方式。

任务：

- 选择一个中低风险业务项目作为试点。
- 梳理项目技术栈、CI、测试、发布流程。
- 确认可接入工具：Git、文件、Shell、Browser、CI。
- 明确安全边界：哪些工具只读，哪些需要审批。
- 建立初始 `.harness/` 模板。

验收：

- 试点项目确定。
- 项目规则和风险清单完成。
- 最小工具清单完成。

## Phase 1：MVP

目标：跑通一条低风险 AI Coding 端到端闭环。

建设内容：

- Task API 原型。
- 轻量 Orchestrator。
- Owner、Planner、Coder、Reviewer 四类 Agent。
- Tool Registry YAML 版。
- Filesystem、Git、Browser MCP 接入。
- `.harness/changes/` 文档自动维护。
- 最小 Trace。

验收场景：

```text
用户提交低风险需求
→ Agent 生成 spec.md 和 tasks.md
→ Reviewer 审查计划
→ Coder 修改代码
→ Reviewer 审查代码
→ QA 执行测试
→ CI 结果进入门禁
→ 用户确认
→ Changes 归档
```

完成标准：

- 至少完成 1 个真实或模拟低风险变更。
- 每个阶段有产出文件。
- 工具调用 100% 留痕。
- CI 门禁能识别测试数为 0 的异常。

## Phase 2：Hardening

目标：将 MVP 加固为可控系统。

建设内容：

- 数据库化 Task、Run、Tool Call、Cost。
- MCP Gateway 初版。
- 权限和审批流。
- Token Budget 和模型路由。
- 轨迹评估规则。
- Langfuse/OpenTelemetry 接入。
- 回归数据集和 Eval Pipeline。

完成标准：

- 高风险工具无法绕过审批。
- 可按任务统计成本、耗时、Token。
- 轨迹评估能识别重复调用、越权、超预算。
- Eval 回归进入 CI。

## Phase 3：Scale

目标：支持多项目、多团队复用。

建设内容：

- 多租户和项目隔离。
- Tool Registry 管理后台。
- Agent/Skill 模板市场。
- 跨项目 `.harness` 初始化工具。
- 成本与质量看板。
- 自动失败复盘和规则建议。

完成标准：

- 至少两个项目接入。
- 支持项目级预算和权限。
- 可比较不同模型、Agent、Skill 的效果。
- 失败案例能沉淀为规则或 Eval 数据。

## 项目里程碑

| 里程碑 | 时间 | 产出 |
| --- | --- | --- |
| M0 | 第 1 周 | 调研、试点项目、初始 `.harness` |
| M1 | 第 2-3 周 | MVP 端到端闭环 |
| M2 | 第 4-6 周 | 权限、预算、Trace、Eval |
| M3 | 第 7-10 周 | 多项目复用和看板 |
| M4 | 第 11-12 周 | 运营机制和模板化推广 |

