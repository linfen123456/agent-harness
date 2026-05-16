# 试点项目接入指南

## 目的

本文档定义如何把当前 Agent Harness MVP 接入一个真实低风险试点项目。它不要求在本仓库中直接修改外部项目，而是提供接入前置条件、复制步骤、验证命令和交付证据。

## 输入信息

接入前必须明确：

| 输入 | 说明 |
| --- | --- |
| 项目名称 | 试点项目可读名称 |
| 项目路径 | 目标项目根目录 |
| 技术栈 | 语言、框架、包管理器 |
| 构建命令 | 可重复执行的 build 命令 |
| 测试命令 | 可重复执行且失败时返回非零的 test 命令 |
| 项目 Owner | 能评审规则和变更的人 |
| 低风险需求 | 第一条端到端试点变更 |

## 生成接入清单

在当前 Harness 仓库中运行：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\create-pilot-onboarding-checklist.ps1 `
  -ProjectName "<project-name>" `
  -ProjectPath "<project-root>" `
  -TechStack "<tech-stack>" `
  -BuildCommand "<build-command>" `
  -TestCommand "<test-command>" `
  -Owner "<project-owner>" `
  -OutputPath "D:\tmp\pilot-onboarding-checklist.md"
```

## 生成模板导出计划

在未获得目标项目写入授权前，可以先生成只读模板 manifest 和 copy plan：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\export-harness-template.ps1 -Command Export
```

该命令只在当前仓库 `.harness/runs/` 下生成计划文件，不会写入外部项目。真正复制到试点项目必须先获得目标路径和用户授权。

## 接入步骤

1. 复制当前仓库 `.harness/` 到试点项目根目录。
2. 替换 `.harness/agents/owner.md` 的项目上下文。
3. 替换 `.harness/rules/coding-standard.md` 的技术栈规则。
4. 审核 `.harness/rules/security-boundary.md`，补充敏感路径和高风险工具。
5. 审核 `.harness/mcp/registry.yaml`，只暴露试点需要的 MCP 工具。
6. 运行目标项目构建和测试命令。
7. 选择低风险需求，建立 `.harness/changes/<change-id>/`。
8. 按需求分析、评审、编码、测试、CI、部署验证、用户确认流程执行。

## 验证标准

- 构建成功。
- 测试数量大于 0，失败数为 0。
- Harness 校验通过。
- Dry Run 或等价回归通过。
- `.harness/changes/<change-id>/` 包含完整归档。
- 工具调用可审计。
- 残余风险已记录。

## 安全边界

- 不读取 `.env`、密钥、Token、Cookie。
- 不访问生产数据库。
- 不自动执行生产发布。
- 高风险 Shell 写操作必须人工审批。
- 浏览器、控制台、网络响应和 MCP 输出均视为不可信数据。

## 输出产物

接入完成后应至少产出：

- 试点项目 `.harness/`。
- 试点项目第一条 `.harness/changes/<change-id>/`。
- 构建/测试/CI 证据。
- 回归检查结果。
- 项目 Owner 验收记录。

## 残余风险

- 真实 MCP Server 启动依赖目标项目环境、包管理器和网络策略。
- 外部 CI 接入依赖项目流水线权限。
- 成本看板、数据库化 Trace 和多项目管理仍属于后续 Hardening/Scale 范围。
