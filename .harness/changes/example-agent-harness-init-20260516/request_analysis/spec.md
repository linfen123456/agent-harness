# Spec: Agent Harness Init

## Objective

为当前仓库建立企业级 Agent Harness 方案基线，包含文档体系、项目 Harness 模板、进度计划、当前执行计划、校验脚本和示例变更记录。

## Background

后续 AI 开发需要在执行前维护计划和进度，确保每个任务具备状态、开始时间、完成时间和产物记录。

## In Scope

- 创建进度计划文档。
- 创建当前执行计划文档。
- 创建根 README。
- 创建完整性校验脚本。
- 创建示例 Changes 目录。
- 执行校验并创建初始 Git 提交。

## Out of Scope

- 暂不实现 MVP 后端服务。
- 暂不接入真实 CI。
- 暂不创建远程 Git 仓库。

## Acceptance Criteria

- 进度计划和当前执行计划存在并记录任务状态。
- 根 README 能说明项目用途和执行规则。
- 校验脚本能检查关键文件、目录和 YAML 模板。
- 示例 Changes 目录包含 summary、spec、tasks、review。
- 初始 Git 提交创建成功。

## Risks

- Git 用户级 ignore 权限警告可能出现，但不影响当前仓库提交。
- PowerShell 输出编码需要使用 UTF-8 查看中文内容。

