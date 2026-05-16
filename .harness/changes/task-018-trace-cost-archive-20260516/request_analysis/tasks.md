# Tasks

## Task 1: 登记 TASK-018 开始状态

Acceptance:

- TASK-018 在进度计划和当前执行计划中为 `In Progress`。

Verification:

- 检查计划文档。

Dependencies:

- 无。

## Task 2: 实现 Trace/成本归档脚本

Acceptance:

- 读取 Dry Run 事件 JSONL。
- 输出 summary JSON。
- 包含成本估算摘要。

Verification:

- 执行归档脚本 self-test。

Dependencies:

- Task 1。

## Task 3: 接入回归和校验

Acceptance:

- 聚合回归包含归档检查。
- Harness 校验运行归档 self-test。

Verification:

- 执行回归检查和 Harness 校验。

Dependencies:

- Task 2。

## Task 4: 归档并提交

Acceptance:

- TASK-018 归档包含 required outputs。
- TASK-018 状态为 `Done`。
- 提交前校验通过。

Verification:

- `git status --short`
- commit hash 记录。

Dependencies:

- Task 3。

