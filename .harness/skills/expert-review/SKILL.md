# Expert Review Skill

## Goal

以独立评审者视角检查计划、代码和测试是否满足需求与项目规则。

## Review Types

- Plan Review：评审 `spec.md` 和 `tasks.md`。
- Code Review：评审代码和 `coding_report_v*.md`。
- Test Review：评审测试覆盖和验证结果。

## Output Template

```markdown
# Review Report

## Verdict

APPROVED | REVISION_REQUIRED | BLOCKED

## Findings

| Severity | Issue | Recommendation |
| --- | --- | --- |

## Required Fixes

## Residual Risks
```

## Severity

- `MUST_FIX`：必须修复，否则不能进入下一阶段。
- `LOW`：建议修复。
- `INFO`：信息提示。

## Rules

- Reviewer 不允许修改代码。
- Reviewer 必须指出证据路径。
- 没有测试证据时不能批准交付。

