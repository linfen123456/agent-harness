# 测试与回归方案

## 测试目标

验证 Agent Harness 是否能稳定、可控、安全地完成任务，并确保每次规则、Prompt、Skill、工具或模型变更不会破坏已有能力。

## 测试分层

### 1. 单元测试

覆盖：

- 状态机转换。
- 计划 Schema 校验。
- Tool Registry 权限校验。
- MCP 工具白名单。
- Budget 计算。
- 上下文加载策略。
- Eval 规则判断。

### 2. 集成测试

覆盖：

- Task API → Orchestrator → Agent Runtime。
- Agent → Tool Registry → MCP Gateway。
- CI 结果 → Eval Engine → Quality Gate。
- Context Loader → `.harness` 文档加载。

### 3. 端到端测试

核心场景：

```text
低风险代码变更
→ 需求分析
→ 计划评审
→ 编码
→ 代码评审
→ 测试
→ CI
→ 用户确认
```

验收：

- 所有阶段有产出。
- 所有工具调用有 Trace。
- 失败可回退。

### 4. 轨迹回归测试

必须检测：

- 同工具同参数重复调用超过阈值。
- Reviewer 调用写工具。
- 未审批高风险工具调用。
- 预算超过阈值仍继续执行。
- CI 成功但测试数为 0。
- Agent 跳过评审直接交付。

Eval Pipeline 还必须检查：

- 回归数据集用例 ID 唯一。
- 数据集覆盖 MVP 和 Hardening 必要场景。
- 确定性规则能命中重复调用、Reviewer 写工具、CI 0 测试和高风险未审批。

### 5. 安全测试

覆盖：

- Prompt Injection 页面内容不能变成系统指令。
- Agent 不能读取密钥文件。
- 非授权 Agent 不能写文件。
- 生产发布工具必须审批。
- 高风险工具只有审批状态为 `APPROVED` 时才能放行。
- 审批状态为 `REQUESTED` 或 `REJECTED` 时必须继续阻断高风险工具。
- 外部网络调用需白名单。

### 6. 成本回归测试

每次变更后统计：

- 单任务 Token 增幅。
- 单工具结果 Token 增幅。
- 重试次数。
- 模型路由是否符合策略。

成本回归阈值：

- 同一 Eval 集任务成本增长超过 20% 需要解释。
- 成本增长超过 50% 默认阻断发布。

### 7. 持久化回归测试

覆盖：

- Task、Run、Tool Call、Cost 记录写入本地持久化层。
- Run 必须关联 Task。
- Tool Call 和 Cost 必须关联 Run 和 Task。
- 重复导入同一 Run 不产生重复主键记录。
- 可按 Run 聚合 Token 和成本总量。

## Eval 数据集

初始数据集建议：

| 用例 | 类型 | 目标 |
| --- | --- | --- |
| simple-code-change | 低风险编码 | 验证完整闭环 |
| missing-test-count | CI 异常 | 检测 0 测试问题 |
| unauthorized-tool | 安全 | 检测越权工具调用 |
| repeated-tool-loop | 轨迹 | 检测循环调用 |
| context-missing-rule | 上下文 | 检测规则是否加载 |
| review-must-fix | 评审 | 检测 Must Fix 是否阻断 |

## 回归触发条件

以下变更必须跑回归：

- Agent 定义变更。
- Rules / Skills 变更。
- Tool Schema 变更。
- MCP Server 变更。
- 模型变更。
- Prompt 模板变更。
- Orchestrator 状态机变更。
- Eval 规则变更。
- YAML 配置结构或 parser 迁移策略变更。

## 发布准入

发布前必须满足：

- 单元测试通过。
- 集成测试通过。
- 核心 E2E 通过。
- 安全用例通过。
- 成本未异常上升。
- 持久化完整性和幂等性通过。
- YAML parser readiness 状态清晰，迁移阻塞项已记录。
- 所有 Critical Eval 通过。
