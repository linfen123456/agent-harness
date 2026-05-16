# Spec: TASK-019 试点项目接入包

## Objective

准备一个本地可生成的试点项目接入包，帮助后续把当前 Agent Harness 接入真实低风险项目。

## Background

当前仓库已经具备 Harness 模板、运行骨架、回归门禁、成本预算、配置 schema 和 Trace 归档。下一步需要将这些能力应用到试点项目。由于当前没有用户指定外部项目路径，本任务先提供接入清单生成脚本和接入指南，不直接修改仓库外项目。

## In Scope

- 新增试点接入清单生成脚本。
- 生成 Markdown 接入清单模板。
- 补充试点接入指南文档。
- 将脚本纳入 Harness 校验。

## Out of Scope

- 不复制文件到外部项目。
- 不修改仓库外目录。
- 不访问生产资源。
- 不执行真实外部 CI。

## Impact Analysis

- 影响 `scripts/`、`docs/planning/` 和 TASK-019 归档。
- 不影响现有运行脚本语义。

## Acceptance Criteria

- 可运行脚本生成试点接入清单 Markdown。
- 接入指南说明输入、步骤、验证和风险。
- Harness 校验通过。

## Risks

- 接入包是模板和清单，不等同于真实项目接入完成。
- 真实项目接入仍需用户指定项目路径、技术栈和测试命令。

## Open Questions

- 试点项目路径、技术栈、构建命令、测试命令和 Owner 仍待用户或项目团队提供。

