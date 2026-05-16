# 技术调研

## 调研目标

本文档调研企业级 Agent Harness 所需的核心技术组件，包括编排框架、MCP、工具治理、记忆、评估、模型网关和可观测方案。

## 核心结论

- Harness 应采用分层架构，而不是单 Agent 大 Prompt。
- Agent 编排必须有显式状态机。
- MCP 适合作为工具标准协议，但必须经过 Tool Registry 和 MCP Gateway。
- 记忆系统必须分离任务状态、执行日志和长期记忆。
- Eval 必须覆盖最终结果和执行轨迹。
- 模型访问必须经过统一网关，以支持路由、预算、审计和降级。

## 技术组件选型

### 1. 编排与状态机

候选方案：

| 方案 | 优点 | 风险 | 适用场景 |
| --- | --- | --- | --- |
| LangGraph | Agent 状态图表达自然，生态成熟 | 深度定制需理解框架模型 | MVP 和中型 Agent 流程 |
| Temporal | 任务可靠性强，重试和长流程成熟 | 引入成本较高 | 企业级长流程、强可靠场景 |
| 自研状态机 | 可控、轻量、易贴合内部流程 | 初期能力少，需要持续维护 | MVP、强定制流程 |

推荐：

- Phase 1 使用自研轻量状态机或 LangGraph。
- Phase 2 如果流程跨小时、跨天、跨服务，评估 Temporal。

### 2. MCP 工具协议

MCP 的价值：

- 标准化工具接入。
- 降低不同模型和 IDE 的适配成本。
- 便于复用社区和内部工具 Server。

企业使用原则：

- MCP Server 不直接暴露给 Agent。
- 所有 MCP 工具进入 Tool Registry。
- 只开放白名单工具。
- 高风险操作必须人工确认。

推荐 MCP Server：

- Git / GitHub / GitLab MCP
- Filesystem MCP
- Browser / Playwright / Chrome DevTools MCP
- Database Readonly MCP
- CI/CD MCP
- Internal API MCP

### 3. Tool Registry

Tool Registry 是工具治理核心。

必须能力：

- 工具元数据登记。
- JSON Schema 输入校验。
- Agent 权限控制。
- 风险等级。
- 超时、限流、预算。
- 调用审计。
- 输出脱敏。

推荐实现：

- Phase 1 用 YAML/JSON 配置 + 拦截器实现。
- Phase 2 抽象为数据库表 + 管理后台。

### 4. 记忆与知识库

候选存储：

| 类型 | 推荐 |
| --- | --- |
| Working State | 进程内 / Redis |
| Session State | Redis |
| Execution Log | PostgreSQL / Object Storage |
| Semantic Memory | PostgreSQL + pgvector / Milvus |
| Wiki 文档 | Git 仓库 Markdown |

关键策略：

- 短期状态不进入长期记忆。
- 长期记忆必须有来源、时间和置信度。
- 记忆检索需要重排序和过期机制。
- 业务规则优先放 Rules/Wiki，不直接依赖向量检索。

### 5. 评估体系

评估类型：

- Deterministic Eval：编译、测试、Schema、规则引擎。
- Trajectory Eval：工具调用顺序、次数、权限、循环检测。
- LLM-as-Judge：开放式总结、文档质量、计划完整性。
- Human Eval：高风险业务判断、抽样校准。

推荐：

- CI 中必须执行 Deterministic Eval。
- 每次 Prompt、Skill、Tool Schema 变更都跑回归集。
- LLM-as-Judge 只作为补充，不替代确定性检查。

### 6. 可观测性

推荐组合：

- OpenTelemetry：统一 Trace 和 Metrics。
- Langfuse / Phoenix：Agent 调用链、Prompt、模型输出观测。
- Prometheus + Grafana：系统指标、成本指标和告警。
- PostgreSQL：审计和任务报表。

必须记录：

- task_id
- agent_id
- model
- prompt_version
- tool_name
- tool_args_hash
- token_usage
- cost
- latency
- status
- error

### 7. 模型网关

候选方案：

- LiteLLM
- OpenAI-compatible Gateway
- 自研模型网关

必须能力：

- 多模型路由。
- 成本统计。
- 超时和重试。
- 限流和配额。
- 审计和日志脱敏。
- 按任务风险选择模型。

推荐：

- Phase 1 直接使用 LiteLLM 或 OpenAI-compatible 网关。
- Phase 2 接入企业统一鉴权和预算。

## 技术风险

| 风险 | 影响 | 缓解 |
| --- | --- | --- |
| Agent 工具越权 | 高 | Tool Registry + RBAC + 审计 |
| 评估误判 | 高 | 确定性检查优先，人工抽检 |
| Token 成本失控 | 高 | Budget + 熔断 + 模型路由 |
| 上下文污染 | 中 | 分层加载 + 记忆过期 |
| 过度平台化 | 中 | 先单项目 MVP，再抽象平台 |
| 文档不维护 | 中 | 每次变更强制更新 Changes 和 Rules |

