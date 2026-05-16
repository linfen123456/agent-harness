# 详细设计

## 1. 任务状态机

标准任务状态：

```text
CREATED
CONTEXT_LOADING
REQUIREMENT_ANALYSIS
PLAN_REVIEW
EXECUTING
CODE_REVIEW
TEST_WRITING
TEST_REVIEW
CI_VERIFYING
DEPLOY_VERIFYING
USER_CONFIRMING
DONE
FAILED
CANCELLED
WAITING_HUMAN
```

状态转换规则：

| 当前状态 | 成功后 | 失败后 |
| --- | --- | --- |
| CREATED | CONTEXT_LOADING | FAILED |
| CONTEXT_LOADING | REQUIREMENT_ANALYSIS | WAITING_HUMAN |
| REQUIREMENT_ANALYSIS | PLAN_REVIEW | WAITING_HUMAN |
| PLAN_REVIEW | EXECUTING | REQUIREMENT_ANALYSIS |
| EXECUTING | CODE_REVIEW | EXECUTING |
| CODE_REVIEW | TEST_WRITING | EXECUTING |
| TEST_WRITING | TEST_REVIEW | TEST_WRITING |
| TEST_REVIEW | CI_VERIFYING | TEST_WRITING |
| CI_VERIFYING | DEPLOY_VERIFYING | EXECUTING 或 TEST_WRITING |
| DEPLOY_VERIFYING | USER_CONFIRMING | EXECUTING |
| USER_CONFIRMING | DONE | WAITING_HUMAN |

硬终止条件：

- `max_steps` 超限。
- `max_tokens` 超限。
- `max_duration` 超限。
- `max_tool_calls` 超限。
- 出现未授权工具调用。
- 评审循环超过上限。

## 2. 声明式计划

Planner 只能输出声明式计划，不直接调用执行工具。

示例：

```json
{
  "goal": "Add order filter rule",
  "risk_level": "medium",
  "steps": [
    {
      "id": "S1",
      "intent": "inspect_code",
      "agent": "researcher",
      "inputs": ["order module", "filter rule"],
      "allowed_tools": ["repo_search", "file_read"],
      "outputs": ["impact_analysis.md"]
    },
    {
      "id": "S2",
      "intent": "implement_change",
      "agent": "coder",
      "depends_on": ["S1"],
      "allowed_tools": ["file_read", "file_write", "test_run"],
      "outputs": ["coding_report_v1.md"]
    }
  ]
}
```

Orchestrator 负责：

- 校验计划结构。
- 根据权限过滤工具。
- 调整执行顺序。
- 插入必要评审。
- 拒绝高风险无审批步骤。

## 3. Agent 定义

Agent 定义字段：

```yaml
name: CoderAgent
role: Implement approved code changes
model_policy:
  default: strong-coding
  fallback: medium-coding
permissions:
  tools:
    - file_read
    - file_write
    - test_run
  denied_tools:
    - production_deploy
    - database_write
context_policy:
  always:
    - .harness/rules/coding-standard.md
  phase:
    - .harness/skills/coding/SKILL.md
quality_gates:
  - build_must_pass
  - coding_report_required
```

## 4. Tool Registry 数据模型

```yaml
tools:
  - name: file_write
    description: Write files in allowed workspace
    input_schema:
      type: object
      required: ["path", "content"]
      properties:
        path:
          type: string
        content:
          type: string
    allowed_agents:
      - CoderAgent
    denied_paths:
      - ".env"
      - "secrets/**"
    risk_level: medium
    requires_human_approval: false
    timeout_ms: 10000
    audit:
      log_input: true
      log_output: false
```

调用拦截顺序：

```text
Tool Request
→ Tool Exists
→ Agent Permission
→ Risk Policy
→ Input Schema
→ Budget Check
→ Rate Limit
→ Human Approval
→ Execute
→ Output Sanitization
→ Audit
```

## 5. MCP Gateway

MCP Gateway 负责把外部 MCP Server 映射为受控工具。

配置示例：

```yaml
mcp_servers:
  browser:
    command: npx.cmd
    args: ["-y", "@playwright/mcp@latest"]
    exposed_tools:
      - browser_navigate
      - browser_snapshot
      - browser_screenshot
    blocked_tools:
      - browser_file_upload
    budget:
      max_calls_per_task: 50
```

策略：

- MCP Server 默认不全量暴露。
- 每个 MCP Server 有独立调用配额。
- 所有结果经过脱敏。
- 浏览器内容视为不可信数据，不能作为系统指令。

## 6. 上下文加载策略

上下文对象：

```json
{
  "task_id": "TASK-001",
  "phase": "EXECUTING",
  "loaded_documents": [
    {
      "path": ".harness/rules/coding-standard.md",
      "version": "git-sha",
      "reason": "phase_required"
    }
  ],
  "token_estimate": 12000
}
```

加载规则：

- L1 常驻上下文控制在总窗口 20% 以内。
- L2 阶段上下文控制在总窗口 30% 以内。
- L3 检索上下文必须带来源引用。
- 超过预算时优先摘要历史，不压缩关键事实和安全规则。

## 7. 评估规则

轨迹评估示例：

```yaml
rules:
  - id: no_repeated_tool_loop
    description: Same tool with same args cannot be called more than 3 times
    condition:
      tool_same_args_count_gt: 3
    severity: high

  - id: reviewer_cannot_write
    description: ReviewerAgent cannot modify files
    condition:
      agent: ReviewerAgent
      tool_in: ["file_write", "shell_write"]
    severity: critical

  - id: ci_must_have_tests
    description: CI success requires at least one test
    condition:
      ci_status: SUCCESS
      total_tests_eq: 0
    severity: critical
```

## 8. 数据存储

核心表：

- `tasks`
- `task_events`
- `agent_runs`
- `tool_calls`
- `model_calls`
- `human_approvals`
- `eval_results`
- `memory_items`
- `cost_records`

最小字段要求：

```text
id
task_id
tenant_id
project_id
created_at
status
payload_json
trace_id
```

## 9. 权限模型

权限维度：

- 用户权限。
- 项目权限。
- Agent 角色权限。
- 工具权限。
- 数据域权限。
- 环境权限。

高风险操作必须同时满足：

- 用户有权限。
- Agent 有权限。
- 工具策略允许。
- 当前阶段允许。
- 审批已完成。

