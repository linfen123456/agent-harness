# Tasks

## Task 1: 登记 TASK-013 开始状态

Acceptance:

- `ai-development-progress-plan.md` 中 TASK-013 为 `In Progress`。
- `current-execution-plan.md` 当前队列包含 TASK-013。

Verification:

- 检查进度计划和执行日志。

Dependencies:

- 无。

## Task 2: 实现状态机和事件记录

Acceptance:

- 新增状态机脚本。
- 支持合法主路径、失败回退、非法转换拒绝。
- 能写入 JSONL 事件。

Verification:

- 执行状态机自检。

Dependencies:

- Task 1。

## Task 3: 实现 Tool Registry

Acceptance:

- 支持工具存在性、Agent 权限、风险审批和敏感路径校验。
- 输出工具校验审计事件。

Verification:

- 执行 Tool Registry 自检。

Dependencies:

- Task 2。

## Task 4: 实现 MCP 配置读取

Acceptance:

- 读取 `.harness/mcp/registry.yaml` 和 `.harness/mcp/policies.yaml`。
- 校验必填字段和白名单工具。

Verification:

- 执行 MCP 配置自检。

Dependencies:

- Task 3。

## Task 5: 实现 Eval 规则读取

Acceptance:

- 读取默认规则和 MVP 回归用例。
- 支持四条最小规则检查。

Verification:

- 执行 Eval 自检。

Dependencies:

- Task 3。

## Task 6: 实现 Dry Run 和基线校验接入

Acceptance:

- Dry Run 输出 `PASS` 和 JSONL 事件文件。
- `validate-harness.ps1` 检查新增脚本并执行轻量自检。

Verification:

- 执行 Dry Run。
- 执行 Harness 校验。

Dependencies:

- Task 2-5。

