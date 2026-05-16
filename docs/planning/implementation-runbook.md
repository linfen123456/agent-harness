# 项目开发实施 Runbook

## 目的

本文档定义从“选定试点项目”到“完成第一条 Agent Harness 闭环”的实际执行步骤。它用于项目经理、架构师、研发负责人和 Agent 执行者协同推进。

## Step 1：选择试点项目

选择标准：

- 有稳定构建和测试命令。
- 有清晰代码结构。
- 有低风险变更需求。
- 项目 Owner 能参与评审。
- 不依赖直接生产写权限。

输出：

- 试点项目名称。
- 代码仓库地址。
- 技术栈。
- 构建命令。
- 测试命令。
- CI 地址。

## Step 2：初始化 `.harness`

操作：

```text
复制当前仓库 `.harness/` 到试点项目根目录。
```

必须替换：

- `.harness/agents/owner.md` 中的项目背景。
- `.harness/rules/coding-standard.md` 中的技术栈规范。
- `.harness/rules/security-boundary.md` 中的敏感路径和高风险工具。
- `.harness/mcp/registry.yaml` 中允许接入的 MCP Server。

输出：

- 试点项目 `.harness/` 初始化完成。
- 项目 Owner 审核通过。

## Step 3：建立第一个变更目录

目录格式：

```text
.harness/changes/<change-type>-<change-name>-<YYYYMMDD>/
├── summary.md
├── request_analysis/
├── coding/
├── unit_test/
├── ci_result/
└── deployment/
```

`summary.md` 初始内容：

```markdown
# Change Summary

## Goal

## Current Phase

## Decisions

## Risks

## Status
```

## Step 4：执行需求分析

输入：

- 用户需求。
- 项目规则。
- 相关代码和业务文档。

产出：

- `request_analysis/spec.md`
- `request_analysis/tasks.md`

检查：

- 是否有验收标准。
- 是否有影响范围。
- 是否有明确 Out of Scope。
- 是否有风险和待确认问题。

## Step 5：执行需求评审

Reviewer 检查：

- 需求是否可执行。
- 任务拆解是否合理。
- 是否有遗漏测试。
- 是否有高风险操作。

通过条件：

- Verdict 为 `APPROVED`。
- 无 `MUST_FIX`。

## Step 6：执行编码

Coder 要求：

- 只实现已批准任务。
- 不做无关重构。
- 记录变更文件。
- 补充或更新测试。

产出：

- `coding/coding_report_v1.md`

## Step 7：执行代码评审

Reviewer 检查：

- 是否满足 spec。
- 是否遵守编码规范。
- 是否有业务语义遗漏。
- 是否有安全风险。
- 是否有测试证据。

不通过时：

- 生成 `code_review_v1.md`。
- 回到编码阶段。
- 第二轮生成 `coding_report_v2.md` 和 `code_review_v2.md`。

## Step 8：执行测试和 CI

必须执行：

- 单元测试。
- 必要集成测试。
- 项目构建。
- CI 或等价验证。

通过条件：

- 构建成功。
- 测试数量大于 0。
- 失败测试为 0。
- 核心路径被覆盖。

## Step 9：部署验证

低风险 MVP 可以使用 staging 或本地等价环境。

检查：

- 健康检查。
- 冒烟测试。
- 关键日志。
- 回滚方案。

## Step 10：复盘和沉淀

任务完成后必须：

- 更新 `summary.md`。
- 把失败点沉淀为 Rule、Skill 或 Eval。
- 记录成本和耗时。
- 给出下一次优化建议。

