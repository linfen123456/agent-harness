# 概要设计

## 架构目标

系统采用“平台 Harness + 项目 `.harness`”双层架构。

- 平台 Harness 提供通用运行时能力：任务、编排、Agent、工具、记忆、评估、可观测。
- 项目 `.harness` 提供项目级知识和流程：规则、技能、Wiki、变更记录、评估数据集。

## 总体架构

```text
User / IDE / API
    |
Task API
    |
Orchestrator
    |
+---+-----------+-----------+-----------+
| Planner Agent | Coder Agent | Reviewer |
+---+-----------+-----------+-----------+
    |
Context Loader ---- .harness / Wiki / RAG
    |
Tool Registry ---- MCP Gateway ---- MCP Servers
    |
State Store / Memory Store / Execution Log
    |
Eval Engine / CI / Observability / Budget
```

## 核心模块

### Task API

职责：

- 接收任务。
- 鉴权和租户识别。
- 初始化预算和风险等级。
- 返回任务状态。

### Orchestrator

职责：

- 驱动状态机。
- 执行声明式计划。
- 管理 Agent 路由。
- 处理重试、回退、暂停和人工确认。

### Agent Runtime

职责：

- 加载 Agent 定义。
- 注入当前阶段上下文。
- 连接模型网关。
- 执行工具调用协议。

### Context Loader

职责：

- 按 L1/L2/L3 加载上下文。
- 对文档进行摘要、引用和版本标记。
- 避免重复加载和上下文污染。

### Tool Registry

职责：

- 注册工具元数据。
- 校验输入。
- 校验权限。
- 执行限流和超时。
- 记录审计。

### MCP Gateway

职责：

- 管理 MCP Server。
- 对 MCP 工具做白名单暴露。
- 统一拦截和策略执行。

### Memory Service

职责：

- 管理 Working State、Session State、Execution Log、Long-term Memory。
- 提供记忆检索、压缩、遗忘和固化。

### Eval Engine

职责：

- 执行确定性评估。
- 执行轨迹评估。
- 管理回归数据集。
- 输出质量报告。

### Observability

职责：

- 采集 Trace、Metrics、Log。
- 成本统计。
- 失败诊断。
- 看板和告警。

## 数据流

### 任务执行流

```text
Create Task
→ Load Project Harness
→ Plan
→ Review Plan
→ Execute
→ Review Code
→ Test
→ CI
→ Deploy Verify
→ User Confirm
→ Archive Changes
```

### 工具调用流

```text
Agent Tool Request
→ Tool Registry
→ Schema Validation
→ RBAC / Policy
→ Human Approval if needed
→ Execute Tool or MCP Gateway
→ Output Sanitization
→ Audit Log
→ Return to Agent
```

### 记忆固化流

```text
Execution Log
→ Failure / Success Analysis
→ Candidate Memory
→ Human or Rule Approval
→ Long-term Memory / Rules / Wiki / Eval Dataset
```

## 部署视图

MVP 推荐单体服务 + 外部基础设施：

```text
agent-harness-api
agent-harness-worker
PostgreSQL
Redis
Object Storage
Model Gateway
MCP Servers
Observability Stack
```

Scale 阶段拆分：

- task-service
- orchestration-service
- agent-runtime-service
- tool-registry-service
- mcp-gateway-service
- memory-service
- eval-service
- observability-service

