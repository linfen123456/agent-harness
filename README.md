# Enterprise Agent Harness Blueprint

这是一个企业级 Agent Harness 方案与落地模板仓库，目标是把 Agent 从 Demo 能力推进到可治理、可评估、可审计、可持续演进的企业级交付体系。

## 当前内容

- 企业级 Agent Harness 总方案：`docs/enterprise-agent-harness-implementation-guide.md`
- 仓库级 Agent 操作指南：`AGENTS.md`
- 分析、调研、需求、架构、执行、测试、运营文档：`docs/`
- 项目级 Harness 模板：`.harness/`
- MCP 注册与策略模板：`.harness/mcp/`
- 轨迹评估与回归数据模板：`.harness/evals/`
- AI 开发进度计划：`docs/planning/ai-development-progress-plan.md`
- 当前执行任务计划：`docs/planning/current-execution-plan.md`

## 快速阅读路径

1. 阅读 [文档索引](docs/README.md)。
2. 阅读 [Agent 操作指南](AGENTS.md)。
3. 阅读 [企业级总方案](docs/enterprise-agent-harness-implementation-guide.md)。
4. 阅读 [执行计划](docs/planning/execution-plan.md)。
5. 阅读 [实施 Runbook](docs/planning/implementation-runbook.md)。
6. 使用 `.harness/` 模板初始化试点项目。

## 开发推进规则

任何后续任务开始前必须维护进度文档：

- 总进度计划：`docs/planning/ai-development-progress-plan.md`
- 当前执行计划：`docs/planning/current-execution-plan.md`

任务开始时：

- 状态改为 `In Progress`
- 写入开始时间
- 写入当前执行记录

任务完成时：

- 状态改为 `Done`
- 写入完成时间
- 写入产物路径和执行记录

阻塞时：

- 状态改为 `Blocked`
- 在当前执行计划中记录阻塞原因和解除条件

## 仓库结构

```text
.
├── .harness/   # 项目级 Agent Harness 模板
├── docs/       # 企业级方案、设计、计划、测试、运营文档
├── scripts/    # 校验和自动化脚本
├── AGENTS.md   # 仓库级 AI Agent 操作指南
├── .gitignore
└── README.md
```

## 下一步

当前 Phase 1 要完成：

- 根 README
- Harness 完整性校验脚本
- 示例 Changes 目录
- 完整性校验执行
- 初始 Git 提交
