# Spec: TASK-017 YAML 配置解析策略

## Objective

将当前 MVP 使用的受限 YAML parser 策略固化为 ADR，并新增 schema 检查脚本，确保 `.harness/mcp/` 和 `.harness/evals/` 配置扩展时不会静默超出当前 parser 能力。

## Background

TASK-013 为避免新增外部依赖，实现了面向当前模板的受限 YAML 读取逻辑。TASK-014/TASK-016 已将相关脚本接入回归门禁。当前残余风险是：未来配置 schema 变复杂时，受限 parser 可能解析不完整但仍被误认为正确。

## In Scope

- 新增 ADR 记录短期受限 parser 与后续正式 YAML 解析依赖策略。
- 新增本地 schema 检查脚本，校验当前 MCP/Eval 配置只使用受支持结构。
- 将 schema 检查接入回归和 Harness 校验。
- 更新 docs 索引和 TASK-017 归档。

## Out of Scope

- 不引入第三方 YAML 解析库。
- 不改写现有 MCP/Eval 配置格式。
- 不接入外部网络或包管理器。

## Impact Analysis

- 影响 `docs/decisions/`、`docs/README.md`。
- 影响 `scripts/harness/` 和 `scripts/validate-harness.ps1`。
- 影响回归门禁输出。

## Acceptance Criteria

- 新增 ADR-002 说明当前策略、替代方案和后续迁移条件。
- Schema 检查脚本可验证当前 MCP registry/policies、Eval rules/dataset。
- Unsupported YAML shape 会在检查中失败。
- Harness 校验通过。

## Risks

- Schema 检查仍是 MVP 约束，不是通用 YAML 解析。
- 后续如配置复杂度提高，必须迁移到正式 YAML parser。

## Open Questions

- 正式 YAML parser 的依赖选择留到需要网络/包管理器和目标运行时确定后再决策。

