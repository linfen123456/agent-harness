# 企业级 Agent Harness 技术落地方案

## 1. 文档目标

本文基于两篇材料整理企业级 Agent Harness 的技术方案：

- 《从零设计生产级 Multi-Agent Harness：架构、评估、记忆、成本与 MCP 工具接入全拆解》
- 《Harness Engineering：耗时一周，我是如何将应用的 AI Coding 率提升至 90% 的》

两篇文章的共同结论是：企业级 Agent 落地的关键不在于单个 Prompt，也不只是更强模型，而是围绕 Agent 构建一套可约束、可评估、可审计、可持续演进的 Harness 工程体系。

本文面向企业内部技术团队、Agent 平台团队、研发效能团队和业务应用团队，目标是给出一套可实施的开发模式、技术架构、项目架构和落地路线。

## 2. 两篇文档讲的是什么

### 2.1 第一篇：生产级 Multi-Agent Harness

第一篇聚焦通用 Multi-Agent 系统的运行时底座。它把 Harness 定义为 Agent 的操作系统，负责把多个 Agent、工具、状态、记忆、调度、评估、安全和成本统一收束到一个可控运行时内。

核心观点：

- Agent 负责局部智能，Harness 负责全局控制。
- 不应让 Agent 自己决定任务生命周期、失败处理、权限和预算。
- 工具不是普通函数，而是生产资源的授权点，必须经过 Tool Registry。
- 状态和记忆要分层管理，避免上下文膨胀、记忆污染和成本失控。
- Multi-Agent 评估不能只看最终答案，还要评估执行轨迹。
- MCP 能标准化工具接入，但 MCP Server 不能直接暴露给 Agent，必须接入 Harness 的治理层。

第一篇更像“平台架构设计文档”，解决的是如何搭建一个生产级 Multi-Agent 平台。

### 2.2 第二篇：AI Coding Harness Engineering 实战

第二篇聚焦企业级存量 Java 应用的 AI Coding 落地。它把 Harness Engineering 定义为围绕 AI Coding Agent 构建约束机制、反馈回路、工作流控制和持续改进循环。

核心观点：

- AI Coding 已从 Prompt Engineering、Context Engineering 演进到 Harness Engineering。
- 企业代码库中的隐性知识必须显性化、结构化、机器可读。
- Agent 不能准确评估自己的产出，必须分离执行 Agent 和评判 Agent。
- 通过 `.harness/` 目录沉淀 Rules、Skills、Wiki、Changes，可以让 Agent 具备项目 Owner 的工作方式。
- 通过需求分析、需求评审、编码实现、编码评审、测试、CI、部署验证等阶段化流程，可以把 AI Coding 从“能写代码”推进到“可交付代码”。

第二篇更像“研发效能落地手册”，解决的是如何在企业工程团队中建立 AI Coding 的标准开发模式。

## 3. 底层原理

### 3.1 Harness 的本质

Harness 是外部化的控制系统。它不假设模型天然可靠，而是通过工程机制约束模型行为。

企业级 Agent 的基本公式：

```text
可靠 Agent = 模型能力 + 上下文架构 + 工具治理 + 执行编排 + 质量门禁 + 可观测性 + 成本控制
```

其中模型只是能力来源，Harness 才是可靠性交付的核心。

### 3.2 Agent 失败的根因

两篇文章总结出的典型失败模式包括：

- 一步到位：复杂任务塞进单个上下文窗口，导致幻觉和工具调用错误。
- 过早宣布完成：功能未验证、编译未通过、测试未跑完就声称完成。
- 自我评估失真：Agent 无法准确判断自己的代码、结论或执行轨迹是否正确。
- 上下文冷启动：每次新会话都重新理解项目，Token 被浪费在重复探索上。
- 工具裸奔：Agent 直接调用高风险工具，缺少权限、审计、限流和人工确认。
- 记忆污染：过期、低质量、重复信息长期进入上下文，影响后续判断。

### 3.3 关键设计原则

- 全局控制权必须属于 Harness，不属于 Agent。
- Planner 只输出声明式计划，不能直接调用执行工具。
- 工具调用必须统一经过 Tool Registry。
- 执行 Agent 和评审 Agent 必须分离。
- 上下文按层加载，避免百科全书式 AGENTS.md。
- 质量门禁必须可程序化验证。
- 所有执行过程必须可追踪、可回放、可审计。
- 每发现一次 Agent 错误，都要把修复沉淀回 Harness。

## 4. 企业级总体技术架构

推荐架构分为九层。

```text
┌──────────────────────────────────────────────┐
│ 用户入口层                                    │
│ Web Console / IDE Plugin / IM Bot / API       │
├──────────────────────────────────────────────┤
│ 任务接入层                                    │
│ Task API / Auth / Tenant / Quota / Request Log│
├──────────────────────────────────────────────┤
│ 编排层                                        │
│ Orchestrator / State Machine / DAG / Queue    │
├──────────────────────────────────────────────┤
│ Agent 层                                      │
│ Planner / Coder / Researcher / Reviewer / QA  │
├──────────────────────────────────────────────┤
│ 上下文层                                      │
│ Rules / Skills / Wiki / RAG / Change Context  │
├──────────────────────────────────────────────┤
│ 工具治理层                                    │
│ Tool Registry / MCP Gateway / RBAC / Audit    │
├──────────────────────────────────────────────┤
│ 记忆与状态层                                  │
│ Working State / Session State / Long Memory   │
├──────────────────────────────────────────────┤
│ 评估与质量层                                  │
│ Unit Eval / Trajectory Eval / CI / LLM Judge   │
├──────────────────────────────────────────────┤
│ 可观测与成本层                                │
│ Trace / Metrics / Budget / Model Routing      │
└──────────────────────────────────────────────┘
```

### 4.1 用户入口层

提供多种使用入口：

- Web Console：任务创建、流程查看、评审确认、成本查看。
- IDE Plugin：面向研发人员的 AI Coding 入口。
- IM Bot：用于需求问答、知识检索、流程通知。
- Open API：供内部平台、CI/CD、研发流程系统集成。

### 4.2 任务接入层

职责：

- 统一创建任务。
- 绑定用户、租户、项目、代码仓库和权限。
- 分配任务优先级和预算。
- 生成任务 ID 和审计日志。

建议任务模型：

```json
{
  "task_id": "TASK-20260516-0001",
  "tenant": "default",
  "project": "price-center",
  "task_type": "coding_change",
  "risk_level": "medium",
  "entrypoint": "ide",
  "created_by": "user_id",
  "budget": {
    "max_tokens": 300000,
    "max_duration_minutes": 60,
    "max_tool_calls": 200
  }
}
```

### 4.3 编排层

编排层是 Harness 的核心，负责：

- 任务生命周期状态机。
- 声明式计划解析。
- Agent 路由。
- 并发与队列。
- 失败重试、降级、回滚。
- 硬终止条件。

推荐任务状态：

```text
CREATED
→ CONTEXT_LOADING
→ PLANNING
→ PLAN_REVIEW
→ EXECUTING
→ EXECUTION_REVIEW
→ TESTING
→ CI_VERIFYING
→ DEPLOY_VERIFYING
→ USER_CONFIRMING
→ DONE / FAILED / CANCELLED
```

### 4.4 Agent 层

至少需要以下角色：

- Owner Agent：任务总控，负责阶段调度和与用户交互。
- Planner Agent：需求理解、任务拆解、声明式计划生成。
- Coder Agent：代码实现。
- Research Agent：代码库、文档、知识库检索。
- Reviewer Agent：计划评审、代码评审、测试评审。
- QA Agent：生成测试、执行验证、检查结果。
- Security Agent：高风险变更、权限、数据安全检查。

角色隔离原则：

- 生成者不评判自己的结果。
- 高权限工具只授予特定 Agent。
- Reviewer 默认只读，不能修改代码。
- Owner 负责调度，不直接承担所有执行细节。

### 4.5 上下文层

上下文按三层加载：

```text
L1 Always Loaded
- Agent 角色说明
- 项目索引
- 核心规则
- 安全边界

L2 Phase Triggered
- 需求分析 Skill
- 编码 Skill
- 测试 Skill
- Review Skill
- 部署 Skill

L3 On Demand
- Wiki
- ADR
- 历史变更
- API 文档
- 业务链路
- 线上 Trace
```

核心原则：

- 常驻上下文只放索引和关键约束。
- 大文档必须按需读取。
- 文档要有明确触发条件。
- 上下文加载过程本身要记录 Trace。

### 4.6 工具治理层

所有工具必须进入 Tool Registry。

工具元数据至少包括：

```yaml
name: repo_search
description: Search code repository
input_schema: {}
allowed_agents:
  - ResearchAgent
  - CoderAgent
risk_level: low
timeout_ms: 10000
rate_limit: 60/min
requires_human_approval: false
audit:
  log_input: true
  log_output: true
  retention_days: 180
```

高风险工具示例：

- 文件写入
- Shell 执行
- 数据库写操作
- 生产发布
- 外部支付
- 发送通知
- 删除资源

这些工具必须默认要求人工确认或强策略限制。

### 4.7 MCP Gateway

MCP 用于标准化工具接入，但企业内不能让 Agent 直接裸连 MCP Server。

推荐链路：

```text
Agent
→ Tool Registry
→ Policy Engine
→ MCP Gateway
→ MCP Server
→ External System
```

MCP Gateway 职责：

- 工具白名单。
- Agent 权限映射。
- 输入 Schema 校验。
- 输出脱敏。
- 调用限流。
- 调用审计。
- 高风险操作 Human-in-the-Loop。

### 4.8 记忆与状态层

状态和记忆分开：

```text
Working State
- 当前步骤临时数据
- 生命周期：单步骤

Session State
- 当前任务共享上下文
- 生命周期：一次任务或会话
- 存储：Redis

Execution Log
- 不可变执行轨迹
- 生命周期：长期
- 存储：PostgreSQL / Object Storage

Long-term Memory
- 项目经验、业务规则、用户偏好
- 生命周期：长期
- 存储：PostgreSQL + Vector DB
```

记忆治理策略：

- 高置信记忆少量前置注入。
- 其他记忆通过 `memory_search` 工具按需检索。
- 定期基于访问频次、重要性、时效性做压缩和遗忘。
- 所有沉淀进长期记忆的信息必须带来源和时间。

### 4.9 评估与质量层

企业级 Eval 分四层：

- Component Eval：单 Agent 是否按职责执行。
- Trajectory Eval：执行步骤是否合理、是否重复、是否越权。
- Task Completion Eval：任务是否满足用户目标。
- Business Eval：采纳率、返工率、处理时长、单位成本。

不同场景使用不同验证方式：

- 代码：编译、单测、集成测试、静态扫描。
- 结构化输出：JSON Schema 校验。
- 权限：规则引擎校验。
- 工具调用：轨迹规则校验。
- 开放式回答：LLM-as-Judge + 人工抽检。

## 5. AI Coding Harness 项目架构

对于具体业务代码仓库，建议在项目根目录增加 `.harness/`：

```text
.harness/
├── agents/
│   ├── owner.md
│   ├── planner.md
│   ├── coder.md
│   └── reviewer.md
├── rules/
│   ├── engineering-structure.md
│   ├── development-process.md
│   ├── coding-standard.md
│   ├── security-boundary.md
│   └── testing-standard.md
├── skills/
│   ├── request-analysis/
│   ├── coding/
│   ├── expert-review/
│   ├── unit-test-write/
│   ├── unit-test-ci/
│   ├── deploy-verify/
│   └── project-analysis/
├── wiki/
│   ├── architecture/
│   ├── domain/
│   ├── api/
│   ├── deployment/
│   └── troubleshooting/
├── changes/
│   └── YYYYMMDD-change-name/
│       ├── summary.md
│       ├── request_analysis/
│       ├── coding/
│       ├── unit_test/
│       ├── ci_result/
│       └── deployment/
├── evals/
│   ├── datasets/
│   ├── trajectory-rules/
│   └── reports/
└── mcp/
    ├── registry.yaml
    ├── policies.yaml
    └── servers.yaml
```

### 5.1 Owner Agent 文档结构

`owner.md` 建议包含：

- 角色定义：说明它是应用 Owner，不是普通聊天助手。
- 项目背景：模块、技术栈、中间件、核心业务约束。
- 配置索引：Rules、Skills、Wiki、MCP 路径。
- 核心职责：需求理解、任务拆解、执行协调、验收、文档维护。
- 工作流程：阶段、输入、输出、质量门禁、失败回退。
- 沟通原则：何时问人、何时继续、何时中止。
- 禁止事项：不得跳过评审、不得无测试交付、不得越权调用工具。

### 5.2 Changes 目录

每个需求单独建目录：

```text
feature-order-filter-20260516/
├── summary.md
├── request_analysis/
│   ├── spec.md
│   ├── tasks.md
│   └── review/
├── coding/
│   ├── coding_report_v1.md
│   └── review/
├── unit_test/
├── ci_result/
└── deployment/
```

`summary.md` 是单个需求的事实来源，必须记录：

- 需求目标。
- 当前阶段。
- 关键决策。
- 变更文件。
- 评审结论。
- 测试结果。
- CI 结果。
- 部署验证结果。
- 未解决风险。

## 6. 基本环境

### 6.1 平台环境

推荐技术栈：

```text
Backend:
- Python FastAPI / Java Spring Boot / Node.js NestJS

Workflow:
- LangGraph / Temporal / 自研状态机

Queue:
- Redis Stream / RabbitMQ / Kafka

Database:
- PostgreSQL

Vector Store:
- pgvector / Milvus / Elasticsearch Vector

Cache:
- Redis

Object Storage:
- MinIO / S3

Observability:
- OpenTelemetry
- Langfuse / Phoenix / Grafana / Prometheus

Model Gateway:
- LiteLLM / 自研模型网关

MCP:
- MCP Gateway
- Filesystem MCP
- Git MCP
- Browser MCP
- Internal API MCP
```

### 6.2 开发环境

最小开发环境：

```text
Node.js >= 20
Python >= 3.11 或 JDK >= 17
Docker / Docker Compose
PostgreSQL >= 15
Redis >= 7
Git
Chrome / Edge
Codex / Claude Code / Cursor 等 Agent IDE
```

### 6.3 模型环境

建议通过模型网关统一接入：

- 强推理模型：规划、复杂编码、关键评审。
- 中等模型：代码解释、普通修改、文档生成。
- 小模型：分类、摘要、格式转换、低风险批处理。

必须记录：

- 模型名称。
- 输入 Token。
- 输出 Token。
- 单次成本。
- 成功率。
- 质量评分。
- 平均耗时。

## 7. 企业级开发模式

### 7.1 标准 10 阶段流程

推荐 AI Coding 流程：

```text
1. 需求分析
2. 需求评审
3. 编码实现
4. 编码评审
5. 单元测试编写
6. 单元测试评审
7. 代码推送
8. CI 验证
9. 部署验证
10. 用户确认
```

每个阶段必须定义：

- Entry Criteria：进入条件。
- Inputs：输入资料。
- Agent：负责角色。
- Tools：允许工具。
- Outputs：产出物。
- Quality Gate：通过标准。
- Failure Route：失败回退路径。

### 7.2 人工确认点

建议至少保留五个 Human-in-the-Loop：

- 需求不明确时确认。
- 计划评审通过后确认。
- 编码评审后确认。
- 高风险工具调用前确认。
- 最终交付前确认。

### 7.3 质量门禁

质量门禁必须机器可验证。

示例：

```text
CI 通过条件：
- build_status == SUCCESS
- total_tests > 0
- failed_tests == 0
- coverage >= project_threshold

Review 通过条件：
- review_status == APPROVED
- must_fix_count == 0
- risk_items 已确认

部署通过条件：
- health_check == PASS
- smoke_test == PASS
- error_rate 未上升
- rollback_plan 存在
```

### 7.4 失败回退

建议失败路由：

```text
需求不清晰 → 回到需求分析
计划不完整 → 回到任务拆解
编译失败 → 回到编码实现
评审不通过 → 回到编码实现
测试用例为 0 → 回到测试编写
CI 失败 → 根据失败类型回到编码或测试
部署验证失败 → 回滚并进入问题分析
```

## 8. 落地路线

### Phase 1：MVP

目标：跑通一条端到端 Agent 业务链路。

建设内容：

- 单项目 `.harness/` 目录。
- Owner / Planner / Coder / Reviewer 四个角色。
- 最小 Orchestrator。
- Tool Registry 基础版。
- 文件、Git、Shell、Browser MCP 接入。
- 基础 Trace。
- 一组回归 Eval。

验收标准：

- 能完成一个低风险代码变更。
- 有 spec、tasks、coding report、review、test、CI 记录。
- 所有工具调用可追踪。
- 人工能复盘完整过程。

### Phase 2：Hardening

目标：从 Demo 变成可控系统。

建设内容：

- 权限模型和高风险工具审批。
- Token Budget 和模型路由。
- 轨迹评估。
- CI 回归评估。
- 长期记忆治理。
- 审计日志和成本看板。
- Review Agent 和执行 Agent 严格隔离。

验收标准：

- Agent 不能越权调用工具。
- CI、测试、Review 门禁可程序化验证。
- 能识别重复工具调用、循环、超预算等异常轨迹。
- 能统计单任务成本和返工率。

### Phase 3：Scale

目标：多项目、多团队、规模化使用。

建设内容：

- 多租户隔离。
- 统一 MCP Gateway。
- Agent 质量排行榜。
- 跨项目 Harness 模板。
- A/B 测试模型和 Prompt。
- 自动知识沉淀。
- 失败案例自动归档并反哺规则。

验收标准：

- 支持多个项目并发使用。
- 支持统一权限和审计。
- Harness 模板可快速复制到新项目。
- 具备成本、质量、效率三类经营指标。

## 9. 可观测性与指标

### 9.1 Trace 指标

必须记录：

- task_id
- agent_name
- model_name
- prompt_version
- tool_name
- tool_input_hash
- tool_output_hash
- start_time
- end_time
- token_usage
- cost
- status
- error

### 9.2 质量指标

- 需求一次通过率。
- 代码评审一次通过率。
- CI 通过率。
- 单测覆盖率。
- Agent 生成代码采纳率。
- 人工返工率。
- 线上缺陷率。
- 高风险操作拦截次数。

### 9.3 成本指标

- 单任务总 Token。
- 单 Agent Token 占比。
- 工具结果 Token 占比。
- 重试 Token 占比。
- 单任务成本。
- 单合格交付成本。
- 预算熔断次数。

## 10. 安全与治理

必须建立以下边界：

- 默认最小权限。
- 工具白名单优先，不使用黑名单兜底。
- 高风险工具必须人工确认。
- 所有输入做 Schema 校验。
- 所有输出做脱敏和审计。
- 不允许 Agent 读取无关密钥、Token、Cookie。
- 不允许 Agent 在未授权情况下访问生产数据。
- 不允许 Agent 跳过 CI、Review、测试直接交付。

## 11. 推荐实施清单

第一周：

- 选择一个中低风险业务项目试点。
- 建立 `.harness/` 基础目录。
- 编写 Owner Agent、开发流程规则、编码规范。
- 接入 Git、文件、Shell、Browser MCP。
- 跑通一个低风险需求。

第二到三周：

- 补充 Review Skill、Test Skill、Deploy Verify Skill。
- 建立 Changes 变更目录规范。
- 将 CI 门禁结构化。
- 引入 Token Budget 和 Trace。
- 建立第一批 Eval 数据集。

第四到六周：

- 建设 Tool Registry 和 MCP Gateway。
- 接入权限、审计、成本看板。
- 引入长期记忆和知识库。
- 抽象项目 Harness 模板。
- 推广到第二个业务项目。

## 12. 结论

Harness Engineering 的核心不是让 Agent 更自由，而是让 Agent 在企业约束下稳定工作。

第一篇解决了 Multi-Agent 平台的生产级运行时设计，强调编排、工具治理、记忆、评估、成本和 MCP 安全接入。第二篇解决了 AI Coding 在企业代码库中的工程化落地，强调规则、技能、知识库、变更追踪和阶段化质量门禁。

企业落地时应把二者结合：

- 平台层建设 Multi-Agent Harness。
- 项目层建设 `.harness/` AI Coding 规范。
- 工具层通过 MCP 标准化接入。
- 治理层通过 Tool Registry、Eval、Trace、Budget 控制风险。
- 组织层通过流程、文档和指标持续演进。

最终目标不是追求 AI 代码率本身，而是在质量可控、过程可审计、成本可度量的前提下，提高研发交付效率。
