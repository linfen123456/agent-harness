# Tasks

## Task 1: 登记 TASK-016 开始状态

Acceptance:

- TASK-016 出现在总进度和当前执行计划中，状态为 `In Progress`。

Verification:

- 检查 `docs/planning/ai-development-progress-plan.md` 和 `docs/planning/current-execution-plan.md`。

Dependencies:

- 无。

## Task 2: 实现成本预算脚本

Acceptance:

- 新增成本统计、预算熔断和模型路由逻辑。
- 使用整数最小单位表示成本。
- 提供自检命令。

Verification:

- 执行成本预算脚本 self-test。

Dependencies:

- Task 1。

## Task 3: 接入回归检查

Acceptance:

- 聚合回归脚本执行成本预算自检。
- 成本项从 `RESIDUAL_RISK` 变为 `PASS`。

Verification:

- 执行 `scripts\harness\regression-check.ps1`。

Dependencies:

- Task 2。

## Task 4: 接入基线校验

Acceptance:

- `scripts/validate-harness.ps1` 检查并运行成本脚本自检。

Verification:

- 执行 `scripts\validate-harness.ps1`。

Dependencies:

- Task 3。

## Task 5: 完成交付归档和提交

Acceptance:

- 归档目录包含 required outputs。
- TASK-016 状态为 `Done`。
- 提交前校验通过。

Verification:

- `git status --short`
- commit hash 记录。

Dependencies:

- Task 4。

