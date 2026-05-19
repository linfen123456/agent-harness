# 项目交付推进清单

## Completion Readiness Update

Current local verdict: `BLOCKED_EXTERNAL`.

Local Agent Harness MVP and Hardening skeleton work is ready for governed pilot use when the local gates pass. `TASK-021` has passed simulated/local-equivalent testing with `test_level=SIMULATED_LOCAL_EQUIVALENT`. Production completion still requires real pilot onboarding, real MCP startup verification, and remote CI evidence.

Readiness command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\harness\completion-readiness.ps1 -Command Check -Root .
```

Roadmap: `docs/planning/phase-4-completion-roadmap.md`.

## 当前状态

| 工作项 | 状态 | 产物 |
| --- | --- | --- |
| 原始资料分析 | Done | `docs/agent-harness-implementation-guide.md` |
| 问题分析 | Done | `docs/analysis/problem-analysis.md` |
| 技术调研 | Done | `docs/analysis/technical-research.md` |
| 需求规格 | Done | `docs/planning/requirements-spec.md` |
| 概要设计 | Done | `docs/architecture/high-level-design.md` |
| 详细设计 | Done | `docs/architecture/detailed-design.md` |
| 执行计划 | Done | `docs/planning/execution-plan.md` |
| 任务拆解 | Done | `docs/planning/development-task-breakdown.md` |
| 测试回归方案 | Done | `docs/testing/test-and-regression-plan.md` |
| 上线运营方案 | Done | `docs/operations/release-and-operations-plan.md` |
| 架构决策记录 | Done | `docs/decisions/ADR-001-agent-harness-architecture.md` |
| `.harness` 模板 | Done | `.harness/` |

## Phase 1 启动条件

- [ ] 选择试点项目。
- [ ] 明确项目技术栈和测试命令。
- [ ] 明确允许 Agent 使用的工具列表。
- [ ] 明确高风险工具审批人。
- [ ] 将 `.harness/` 模板复制到试点项目。
- [ ] 选择一个低风险需求作为试点。

## Phase 1 完成条件

- [ ] 完成一个端到端低风险 AI Coding 任务。
- [ ] 生成完整 `.harness/changes/<change-id>/`。
- [ ] 工具调用 100% 可审计。
- [ ] CI 结果进入质量门禁。
- [ ] 任务成本和 Token 可统计。
- [ ] 形成一次复盘报告。

## 项目接入检查

### 代码仓库

- [ ] 有清晰构建命令。
- [ ] 有测试命令。
- [ ] 有 CI 流程。
- [ ] 有代码规范。
- [ ] 有可回滚分支策略。

### 安全边界

- [ ] 敏感文件路径已列入黑名单。
- [ ] 生产数据访问默认关闭。
- [ ] 发布工具默认需要审批。
- [ ] Shell 写操作默认需要审批。

### 知识资产

- [ ] 架构说明已写入 Wiki。
- [ ] 核心业务链路已写入 Wiki。
- [ ] 编码规范已写入 Rules。
- [ ] 常见问题已写入 troubleshooting。

### 评估资产

- [ ] 至少 5 个回归用例。
- [ ] 至少 3 条轨迹规则。
- [ ] 至少 1 个安全用例。
- [ ] 至少 1 个成本回归阈值。

## 下一步执行建议

1. 选定一个 Java 或 Web 项目作为试点。
2. 将 `.harness/` 模板复制到试点项目根目录。
3. 用真实项目规则替换模板中的通用规则。
4. 选择一个低风险需求执行完整流程。
5. 根据失败点更新 Rules、Skills 和 Eval。
