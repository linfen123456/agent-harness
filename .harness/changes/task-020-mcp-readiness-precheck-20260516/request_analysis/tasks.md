# Tasks

## Task 1: 登记 TASK-020 开始状态

Acceptance:

- TASK-020 在进度计划和当前执行计划中为 `In Progress`。

Verification:

- 检查计划文档。

Dependencies:

- 无。

## Task 2: 实现 MCP readiness 脚本

Acceptance:

- 读取 MCP 配置。
- 检查 command 可解析性。
- 输出 blocked 条件。

Verification:

- 执行 readiness 脚本。

Dependencies:

- Task 1。

## Task 3: 接入校验并归档

Acceptance:

- `validate-harness.ps1` 运行 readiness self-test。
- TASK-020 归档完整。

Verification:

- Harness 校验通过。

Dependencies:

- Task 2。

