# Tasks

## Task 1: 登记 TASK-017 开始状态

Acceptance:

- TASK-017 在进度计划和当前执行计划中为 `In Progress`。

Verification:

- 检查计划文档。

Dependencies:

- 无。

## Task 2: 新增 ADR-002

Acceptance:

- ADR 说明受限 parser 的上下文、决策、替代方案和后续迁移条件。
- `docs/README.md` 索引包含 ADR-002。

Verification:

- 人工检查 ADR 和 docs 索引。

Dependencies:

- Task 1。

## Task 3: 实现 YAML schema 检查脚本

Acceptance:

- 检查 MCP registry/policies 和 Eval rules/dataset 当前支持字段。
- 遇到不支持的嵌套、未知顶层结构或缺失必填字段时失败。

Verification:

- 执行 schema 检查 self-test。

Dependencies:

- Task 2。

## Task 4: 接入回归和基线校验

Acceptance:

- 聚合回归包含 YAML schema 检查项。
- `validate-harness.ps1` 运行 schema 检查。

Verification:

- 执行回归检查和 Harness 校验。

Dependencies:

- Task 3。

## Task 5: 归档并提交

Acceptance:

- TASK-017 归档包含 required outputs。
- TASK-017 状态为 `Done`。
- 提交前校验通过。

Verification:

- `git status --short`
- commit hash 记录。

Dependencies:

- Task 4。

