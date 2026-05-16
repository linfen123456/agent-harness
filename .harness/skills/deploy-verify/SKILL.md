# Deploy Verify Skill

## Goal

验证变更在目标环境中可安全运行，并具备回滚方案。

## Required Checks

- 构建产物存在。
- 配置项完整。
- 健康检查通过。
- 冒烟测试通过。
- 日志无新增关键错误。
- 回滚方案存在。

## Output Template

```markdown
# Deployment Verification Report

## Environment

## Version

## Checks

## Smoke Test

## Observed Metrics

## Rollback Plan

## Verdict
```

