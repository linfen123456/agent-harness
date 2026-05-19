# TASK-032 Task Breakdown

| Step | Owner Role | Output | Acceptance Criteria | Verification |
| --- | --- | --- | --- | --- |
| 1 | Delivery Manager | TASK-032 registered | Current plan and progress plan include the task | Docs diff review |
| 2 | Architect | Completion roadmap | Remaining work is categorized by local, blocked, and production future work | Roadmap review |
| 3 | Implementer | Completion readiness script | Script emits readiness JSON and self-test passes | `completion-readiness.ps1 -Command SelfTest` |
| 4 | QA | Regression integration | Validation and regression include completion readiness | `validate-harness.ps1`, `regression-check.ps1` |
| 5 | Documentation | Docs index/checklist updates | Roadmap is discoverable and delivery status is explicit | Docs diff review |
| 6 | Reviewer | Multi-role review | Architecture, QA, Security/DevOps findings have no blocking local issue | Review archive |
| 7 | Integrator | Commit | Clean working tree except ignored runtime output after commit | `git status --short --ignored` |
