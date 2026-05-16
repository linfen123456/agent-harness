# Request Analysis Skill

## Goal

将用户需求转化为可评审、可执行、可验收的规格说明。

## Required Output

生成：

- `spec.md`
- `tasks.md`

## Spec Template

```markdown
# Spec: <change name>

## Objective

## Background

## In Scope

## Out of Scope

## Impact Analysis

## Acceptance Criteria

## Risks

## Open Questions
```

## Task Template

```markdown
# Tasks

## Task 1: <title>

Acceptance:
- ...

Verification:
- ...

Dependencies:
- ...
```

## Rules

- 不明确的高影响需求必须暂停确认。
- 不得直接进入编码。
- 所有假设必须写入 `spec.md`。

