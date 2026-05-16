# Tasks

## Task 1: 登记 TASK-014 开始状态

Acceptance:

- 总进度计划中 TASK-014 为 `In Progress`。
- 当前执行计划包含 TASK-014 和开始日志。

Verification:

- 检查 `docs/planning/ai-development-progress-plan.md` 和 `docs/planning/current-execution-plan.md`。

Dependencies:

- 无。

## Task 2: 执行 Dry Run 和 Harness 校验

Acceptance:

- Dry Run 返回 `PASS`。
- Harness 校验返回 `PASS`。

Verification:

- 运行 `scripts\harness\dry-run.ps1`。
- 运行 `scripts\validate-harness.ps1`。

Dependencies:

- Task 1。

## Task 3: 执行回归检查

Acceptance:

- 回归报告覆盖基础、状态机、工具治理、MCP、Eval、成本、安全。
- 未覆盖项记录为残余风险或后续任务。

Verification:

- 检查 `unit_test/test_report.md` 和 `review/regression_review_v1.md`。

Dependencies:

- Task 2。

## Task 4: 修复发现的问题

Acceptance:

- 所有 `MUST_FIX` 均已解决。
- 修复后重新运行 Dry Run 和 Harness 校验。

Verification:

- 修复报告或编码报告说明变更。

Dependencies:

- Task 3。

## Task 5: 完成交付归档和进度收口

Acceptance:

- 归档目录包含 spec、tasks、coding/test/review/ci/deployment/summary。
- TASK-014 标记为 `Done`。
- 必要阶段状态更新。

Verification:

- `git status --short` 检查。
- 提交前运行 Harness 校验。

Dependencies:

- Task 4。

