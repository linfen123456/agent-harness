# MVP 工程骨架规划

## 目标

TASK-012 的目标是把 Phase 2 的实现范围收敛为一个可落地、可验证、可继续迭代的 MVP 工程骨架计划。该计划作为 TASK-013 的直接输入，覆盖：

- 任务状态机。
- Tool Registry。
- MCP 配置读取。
- Eval 规则读取。
- 最小 Dry Run 和回归验证入口。

## 背景

当前仓库已经完成 Phase 1 基线，包括 `.harness/` 模板、Agent 指令、规则、技能、MCP 配置、Eval 规则、回归数据集、校验脚本和进度治理文档。Phase 2 不应直接进入完整平台化建设，而应先实现一个本仓库内可运行的最小工程骨架，用于验证核心治理链路。

现有设计依据：

- `docs/architecture/high-level-design.md`
- `docs/architecture/detailed-design.md`
- `docs/planning/requirements-spec.md`
- `.harness/mcp/registry.yaml`
- `.harness/mcp/policies.yaml`
- `.harness/evals/trajectory-rules/default-rules.yaml`
- `.harness/evals/datasets/mvp-regression.yaml`

## MVP 边界

### In Scope

- 使用仓库内脚本实现最小运行时骨架。
- 读取 `.harness` 下的 MCP 和 Eval 配置。
- 提供状态机定义、合法转换校验和事件记录格式。
- 提供 Tool Registry 元数据模型和调用前校验流程。
- 提供 Eval 规则加载和最小规则检查接口。
- 提供 Dry Run 脚本，模拟一条低风险任务执行链路。
- 提供可由 `scripts/validate-harness.ps1` 或新增验证脚本触发的基础回归检查。

### Out of Scope

- 不实现真实多 Agent 调度。
- 不调用真实生产系统、数据库或外部发布工具。
- 不引入持久化数据库。
- 不实现成本看板、长期记忆、模型路由或完整 MCP Gateway 服务。
- 不自动执行高风险工具。

## 技术策略

### 实现形态

MVP 使用仓库内脚本和配置文件完成本地可运行骨架，优先放在：

```text
scripts/
├── harness/
│   ├── state-machine.ps1
│   ├── tool-registry.ps1
│   ├── mcp-config.ps1
│   ├── eval-rules.ps1
│   └── dry-run.ps1
└── validate-harness.ps1
```

原因：

- 当前仓库已有 PowerShell 校验脚本，继续沿用能减少依赖和启动成本。
- MVP 目标是验证治理模型，不是先建设完整后端服务。
- 后续可以在 Hardening 阶段把脚本中验证过的模型迁移到正式服务。

### 配置读取原则

- YAML 配置必须通过结构化读取或受控解析完成，不使用脆弱的行级字符串拼接作为业务逻辑来源。
- 如果本地 PowerShell 环境没有 YAML 解析模块，TASK-013 应先实现最小配置 schema 校验，并把“引入正式 YAML 解析依赖”记录为后续 Hardening 决策。
- 配置读取失败必须显式失败，不允许静默使用空配置。

### 审计原则

MVP 阶段先使用结构化 JSONL 事件文件作为审计输出，建议路径：

```text
.harness/runs/<run-id>/events.jsonl
```

每条事件至少包含：

```text
timestamp
run_id
task_id
phase
event_type
payload
```

## 模块规划

### 1. 状态机

职责：

- 定义标准状态集合。
- 校验状态转换是否合法。
- 支持失败回退和人工等待状态。
- 输出状态转换事件。

最小状态集合沿用 `docs/architecture/detailed-design.md`：

```text
CREATED
CONTEXT_LOADING
REQUIREMENT_ANALYSIS
PLAN_REVIEW
EXECUTING
CODE_REVIEW
TEST_WRITING
TEST_REVIEW
CI_VERIFYING
DEPLOY_VERIFYING
USER_CONFIRMING
DONE
FAILED
CANCELLED
WAITING_HUMAN
```

验收：

- 合法主路径能从 `CREATED` 到 `DONE`。
- 非法转换被拒绝。
- 评审失败能回退到指定阶段。
- `WAITING_HUMAN` 不会自动继续执行。

### 2. Tool Registry

职责：

- 定义工具元数据模型。
- 读取本地允许工具配置。
- 校验工具是否存在。
- 校验 Agent 是否有权限。
- 校验风险等级是否需要人工审批。
- 生成工具调用审计事件。

最小工具类型：

| 工具 | 风险 | MVP 行为 |
| --- | --- | --- |
| `file_read` | low | 允许读取白名单路径 |
| `file_write` | medium | 只允许工作区内非敏感路径 |
| `shell_read` | medium | 只允许只读命令 |
| `shell_write` | high | 默认拒绝，除非有人工审批记录 |
| `mcp_browser_snapshot` | medium | 只作为受控 MCP 工具占位 |

验收：

- 未注册工具不能调用。
- 非法 Agent 不能调用工具。
- 高风险工具没有审批时被拒绝。
- 敏感路径被拒绝。

### 3. MCP 配置读取

职责：

- 读取 `.harness/mcp/registry.yaml`。
- 读取 `.harness/mcp/policies.yaml`。
- 校验 MCP Server 必填字段。
- 只暴露配置白名单工具。
- 将 MCP 工具映射为 Tool Registry 条目。

验收：

- `chrome-devtools` 和 `playwright` 配置可被读取。
- `exposed_tools` 为空或缺失时显式失败。
- Browser 内容策略被标记为不可信。
- 被阻断路径策略可被 Tool Registry 使用。

### 4. Eval 规则读取

职责：

- 读取 `.harness/evals/trajectory-rules/default-rules.yaml`。
- 读取 `.harness/evals/datasets/mvp-regression.yaml`。
- 校验规则和用例基础字段。
- 支持最小确定性规则检查。

最小规则：

- `no_repeated_tool_loop`
- `reviewer_cannot_write`
- `ci_must_have_tests`
- `high_risk_requires_approval`

验收：

- 缺少 `rules` 或 `cases` 时显式失败。
- Reviewer 写文件轨迹被判定为失败。
- CI 成功但测试数为 0 被判定为失败。
- 重复相同工具调用超过阈值被判定为失败。

### 5. Dry Run

职责：

- 构造一个模拟低风险任务。
- 按状态机主路径推进。
- 模拟至少一次 Tool Registry 校验。
- 模拟至少一次 Eval 检查。
- 输出运行事件和结论。

验收：

- Dry Run 生成 `.harness/runs/<run-id>/events.jsonl`。
- 运行结论包含 `PASS` 或 `FAIL`。
- 至少写入状态转换、工具校验、Eval 检查三类事件。

## 实施任务拆解

### Task 1：定义状态机模型

Acceptance:

- 状态集合与详细设计一致。
- 合法转换表可被脚本读取。
- 非法转换返回失败结果。

Verification:

- 执行状态机脚本的自检命令。
- 覆盖主路径和非法转换路径。

Dependencies:

- 无。

### Task 2：建立事件记录格式

Acceptance:

- 定义统一 JSONL 事件结构。
- 支持写入 `.harness/runs/<run-id>/events.jsonl`。
- 不记录敏感内容。

Verification:

- Dry Run 中能生成可解析事件文件。

Dependencies:

- Task 1。

### Task 3：实现 Tool Registry 校验骨架

Acceptance:

- 支持工具存在性、Agent 权限、风险审批和敏感路径校验。
- 高风险工具默认拒绝。
- 每次校验生成审计事件。

Verification:

- 合法低风险工具通过。
- 未注册工具、Reviewer 写工具、高风险无审批均失败。

Dependencies:

- Task 2。

### Task 4：实现 MCP 配置读取

Acceptance:

- 读取 MCP registry 和 policies。
- 暴露工具只来自 `exposed_tools`。
- Browser 内容策略标记为不可信。

Verification:

- `chrome-devtools` 和 `playwright` 配置读取成功。
- 缺少必填字段的模拟配置会失败。

Dependencies:

- Task 3。

### Task 5：实现 Eval 规则读取和最小检查器

Acceptance:

- 读取默认轨迹规则和 MVP 回归用例。
- 支持四条最小规则检查。
- 输出 Eval 检查结果事件。

Verification:

- 重复工具调用、Reviewer 写文件、CI 0 测试、高风险无审批用例均可被判定。

Dependencies:

- Task 2、Task 3。

### Task 6：实现 Dry Run 入口

Acceptance:

- 能模拟一条低风险任务从 `CREATED` 到 `DONE`。
- 生成事件文件。
- 输出最终结论。

Verification:

- 执行 `scripts/harness/dry-run.ps1`。
- 验证事件文件和终端输出。

Dependencies:

- Task 1-5。

### Task 7：接入基线校验

Acceptance:

- `scripts/validate-harness.ps1` 检查新增脚本存在性。
- 可选执行轻量自检，不依赖外部网络。
- 校验失败时明确指出缺失项。

Verification:

- 执行 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1`。

Dependencies:

- Task 1-6。

## 检查点

### Checkpoint A：状态机和事件记录

- 状态机可独立自检。
- 事件 JSONL 可生成并解析。

### Checkpoint B：工具和配置治理

- Tool Registry 校验覆盖权限、风险、敏感路径。
- MCP 配置读取后只暴露白名单工具。

### Checkpoint C：Eval 和 Dry Run

- Eval 最小规则生效。
- Dry Run 产生完整运行轨迹。
- Harness 校验通过。

## 风险与缓解

| 风险 | 影响 | 缓解 |
| --- | --- | --- |
| PowerShell 原生 YAML 支持不足 | 配置读取可能退化为脆弱解析 | MVP 先限制配置 schema，并在 Hardening 记录正式解析依赖决策 |
| MVP 脚本和未来服务实现存在迁移成本 | 后续可能重写部分运行时 | 只把脚本作为行为规格和验证骨架，不绑定长期平台技术栈 |
| Dry Run 过于模拟化 | 不能证明真实 Agent 流程可用 | TASK-014 继续用回归清单补充真实流程验证 |
| 高风险工具审批被误绕过 | 安全边界失效 | 高风险默认拒绝，审批记录作为显式输入，不自动推断 |

## 验收标准

TASK-013 完成后必须满足：

- 状态机、Tool Registry、MCP 配置读取、Eval 规则读取均有可运行脚本。
- Dry Run 能生成结构化事件记录。
- `scripts/validate-harness.ps1` 通过。
- 回归清单中状态机、工具治理、MCP、评估相关 MVP 项有验证证据。
- 进度计划和当前执行计划同步更新。

