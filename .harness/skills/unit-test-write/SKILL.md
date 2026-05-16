# Unit Test Write Skill

## Goal

为本次变更编写或更新有业务价值的测试。

## Principles

- 改动驱动测试。
- 测试靠近被改动模块。
- 覆盖主路径和失败路径。
- 不写无断言测试。

## Required Output

```markdown
# Test Report

## Test Scope

## Test Cases

## Commands

## Results

## Coverage Notes
```

## Rules

- 如果没有测试框架，必须在报告中说明并给出替代验证。
- CI 测试数量为 0 不能视为通过。
- Mock 必须保持业务语义，不得只为通过测试而造假。

