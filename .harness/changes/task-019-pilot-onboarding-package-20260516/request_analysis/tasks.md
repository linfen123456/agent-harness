# Tasks

## Task 1: 登记 TASK-019 开始状态

Acceptance:

- TASK-019 在进度计划和当前执行计划中为 `In Progress`。

Verification:

- 检查计划文档。

Dependencies:

- 无。

## Task 2: 实现接入清单生成脚本

Acceptance:

- 脚本输出 Markdown 接入清单。
- 支持参数化项目名称、路径、技术栈、构建命令和测试命令。

Verification:

- 执行脚本生成示例清单到临时目录。

Dependencies:

- Task 1。

## Task 3: 补充接入指南

Acceptance:

- 新增试点接入指南文档。
- 文档包含步骤、输入、输出、验证和残余风险。

Verification:

- docs 索引包含该指南。

Dependencies:

- Task 2。

## Task 4: 接入校验并提交

Acceptance:

- Harness 校验检查新增脚本和指南。
- TASK-019 状态为 `Done`。

Verification:

- `scripts\validate-harness.ps1`
- `git status --short`

Dependencies:

- Task 3。

