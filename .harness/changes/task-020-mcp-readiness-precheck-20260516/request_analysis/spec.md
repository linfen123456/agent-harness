# Spec: TASK-020 MCP Server readiness 预检

## Objective

提供本地可运行的 MCP Server readiness 预检脚本，明确当前仓库能验证的 MCP 配置、命令可用性和真实启动验证阻塞条件。

## Background

TASK-014 将真实 MCP Server 启动/失败行为标记为残余风险。当前环境可能没有网络或包下载权限，直接启动 `npx` MCP Server 可能需要人工批准。本任务先固化 readiness 预检：验证配置和命令形态，输出真实启动所需条件，不越权下载或启动外部服务。

## In Scope

- 读取 `.harness/mcp/registry.yaml`。
- 校验每个 MCP Server 的 command、args、exposed_tools。
- 检查 command 是否在本地可解析。
- 输出 readiness summary，标记真实启动验证是否 blocked。
- 接入 Harness 校验。

## Out of Scope

- 不执行 `npx -y ...` 下载。
- 不启动真实 MCP Server。
- 不访问网络。
- 不打开浏览器或上传文件。

## Impact Analysis

- 影响 `scripts/harness/` 和 `scripts/validate-harness.ps1`。
- 影响 TASK-020 归档和进度计划。

## Acceptance Criteria

- MCP readiness 脚本本地运行成功。
- 输出每个 MCP Server 的配置状态和真实启动阻塞条件。
- Harness 校验通过。

## Risks

- Readiness 通过不代表 MCP Server 真实启动成功。
- 真实启动仍需要网络/包权限和目标环境确认。

## Open Questions

- 是否允许执行 `npx` 下载和真实 MCP Server 启动，需要用户后续明确授权。

