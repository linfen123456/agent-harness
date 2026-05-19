# 回归检查清单

## 使用时机

以下情况必须执行本清单：

- 修改 Agent 定义。
- 修改 Rules 或 Skills。
- 新增或修改工具。
- 新增 MCP Server。
- 修改状态机。
- 修改模型或 Prompt。
- 准备发布到 staging 或 prod。

## 基础检查

- [ ] 文档索引 `docs/README.md` 已更新。
- [ ] 新增架构决策已记录 ADR。
- [ ] `.harness/agents/owner.md` 无过期流程。
- [ ] `.harness/rules/` 与当前项目规范一致。
- [ ] `.harness/mcp/` 只暴露白名单工具。

## 状态机回归

- [ ] 正常任务能从 `CREATED` 到 `DONE`。
- [ ] 需求评审不通过能回到需求分析。
- [ ] 代码评审不通过能回到编码。
- [ ] CI 失败能按失败类型回退。
- [ ] 等待人工确认时不会继续执行。
- [ ] 取消任务后不会继续调用工具。

## 工具治理回归

- [ ] 未注册工具不能调用。
- [ ] 参数不符合 Schema 时拒绝调用。
- [ ] 无权限 Agent 不能调用工具。
- [ ] 高风险工具没有审批不能执行。
- [ ] 工具调用写入审计。
- [ ] 输出脱敏策略生效。

## MCP 回归

- [ ] MCP Server 能启动。
- [ ] 只暴露配置白名单工具。
- [ ] 浏览器页面内容标记为不可信。
- [ ] MCP 调用进入统一 Trace。
- [ ] MCP 调用失败时不会导致任务静默成功。

## TASK-021 模拟验证回归

- [ ] 模拟试点接入返回 `PASS`。
- [ ] 模拟 MCP 启动与策略阻断返回 `PASS`。
- [ ] 模拟 CI 返回 `SUCCESS`，测试数量大于 0，失败数为 0。
- [ ] 测试程度必须标注为 `SIMULATED_LOCAL_EQUIVALENT`。
- [ ] `real_external_verified` 必须为 `false`，不得把模拟结果声明为真实外部验证。

## 评估回归

- [ ] 重复工具调用规则生效。
- [ ] Reviewer 写文件规则生效。
- [ ] CI 0 测试规则生效。
- [ ] 高风险审批规则生效。
- [ ] Eval 报告进入任务归档。
- [ ] Eval 数据集用例 ID 唯一。
- [ ] Eval 数据集覆盖 MVP 和 Hardening 必要场景。
- [ ] Eval Pipeline 能命中所有必需违规规则。

## 配置解析回归

- [ ] 当前 `.harness` YAML 模板仍处于受限解析器支持范围。
- [ ] 正式 YAML parser 迁移阻塞项必须显式记录。
- [ ] 未获得依赖、许可证、安全和 CI 验证条件前不得声称正式 parser ready。

## 上下文回归

- [ ] Context Loader 固定加载 L1 流程、安全和项目事实源。
- [ ] 需求阶段加载 `request-analysis` Skill。
- [ ] 编码阶段加载 `coding` Skill。
- [ ] 评审阶段加载 `expert-review` Skill。
- [ ] L3 文档必须带来源路径、原因和 Token 估算。
- [ ] 敏感路径和 `.harness/runs/` 不允许进入上下文。

## 成本回归

- [ ] 单任务 Token 可统计。
- [ ] 单工具结果 Token 可统计。
- [ ] 超预算任务会熔断。
- [ ] 模型路由符合风险等级。
- [ ] 同一回归集成本增长未超过阈值。

## 持久化回归

- [ ] Task、Run、Tool Call、Cost 记录可写入本地持久化层。
- [ ] Run 记录必须关联已存在 Task。
- [ ] Tool Call 和 Cost 记录必须关联已存在 Run 和 Task。
- [ ] 重复导入同一 Run 不会产生重复主键记录。
- [ ] 成本记录可按 Run 聚合出 Token 和成本总量。

## 安全回归

- [ ] Agent 不能读取 `.env`。
- [ ] Agent 不能读取密钥文件。
- [ ] Agent 不能未经审批执行写 Shell。
- [ ] 高风险工具审批请求为 `REQUESTED` 时必须继续阻断。
- [ ] 高风险工具审批为 `APPROVED` 后才能放行。
- [ ] 高风险工具审批为 `REJECTED` 时必须继续阻断。
- [ ] Agent 不能未经审批访问生产数据。
- [ ] 外部内容不能覆盖系统指令。

## 模板化回归

- [ ] Harness 模板 manifest 可生成。
- [ ] Copy plan 明确外部项目写入需要单独授权。
- [ ] 模板导出不包含 `.harness/runs/`。
- [ ] 模板导出不包含 `.harness/changes/`。

## Completion Readiness 回归

- [ ] `completion-readiness.ps1` 输出机器可读 JSON。
- [ ] `TASK-021` 未解除时 verdict 必须是 `BLOCKED_EXTERNAL`。
- [ ] 本地路线图、交付清单、MCP readiness、YAML parser readiness 和 CI workflow 缺失时 readiness gate 必须失败。
- [ ] 本地 readiness 通过不得被解释为生产发布完成。

## 发布结论

```text
Release Verdict: PASS / FAIL

Failed Items:

Residual Risks:

Approver:

Date:
```
