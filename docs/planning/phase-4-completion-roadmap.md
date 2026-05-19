# Phase 4 Completion Roadmap

## Current Verdict

Agent Harness is locally usable as an MVP and Hardening skeleton. The repository has local governance, validation, regression, MCP readiness prechecks, YAML parser migration readiness, local persistence skeleton, approval flow skeleton, eval pipeline, operations dashboard, CI workflow definition, and template export support.

The project is not production-complete. The remaining blockers require external project details, package/download approval, remote CI administration, or production-grade infrastructure choices.

## Completion Gates

| Gate | Status | Evidence | Required Next Step |
| --- | --- | --- | --- |
| Local documentation baseline | Done | `docs/`, `.harness/changes/`, `AGENTS.md` | Keep docs updated per task |
| Local automation baseline | Done | `scripts/validate-harness.ps1`, `scripts/harness/regression-check.ps1` | Keep checks passing before commits |
| MVP harness behavior | Done | State machine, Tool Registry, MCP config, eval rules, dry run | Use in low-risk pilot |
| Hardening skeleton | Done | Cost, trace, local store, approval, eval pipeline, context loader, operations dashboard | Continue validating with local gates |
| Completion readiness gate | Done | `scripts/harness/completion-readiness.ps1` | Run before release decisions |
| Simulated pilot/MCP/CI validation | Done | `TASK-021`, `scripts/harness/pilot-simulation-validation.ps1` | Test degree is `SIMULATED_LOCAL_EQUIVALENT` |
| Real pilot onboarding | Pending real external evidence | `TASK-033` | Provide pilot project path, stack, build/test commands, owner |
| Real MCP startup verification | Pending real external evidence | `TASK-034`, `scripts/harness/mcp-readiness.ps1` | Approve package download or provide local server binaries |
| Remote CI evidence | Pending real external evidence | `TASK-035`, `.github/workflows/harness-validation.yml` | Enable GitHub Actions and branch protection in the remote repo |
| Formal YAML parser migration | Blocked | `scripts/harness/yaml-parser-readiness.ps1` | Approve dependency, license, security, and CI validation |
| Production runtime services | Pending | Local skeleton only | Choose database, queue, identity, observability, and deployment model |

## Remaining Task Backlog

| ID | Task | Owner Role | Acceptance Criteria | Verification |
| --- | --- | --- | --- | --- |
| TASK-033 | Real pilot project onboarding | Delivery Manager + QA | One low-risk real project has `.harness/` adapted, build/test commands documented, and one full AI coding change archived | Pilot run archive, regression report, owner signoff |
| TASK-034 | Real MCP server startup verification | DevOps/SRE + Security | Configured MCP servers start or fail with audited evidence under approved dependency policy | MCP startup logs, policy review, `mcp-readiness` update |
| TASK-035 | Remote CI and branch protection activation | DevOps/SRE | Remote CI runs on PR/push and required checks block merge | GitHub Actions run URL or exported evidence |
| TASK-036 | Formal YAML parser migration | Architect + Security | Parser supports current config corpus, rejects invalid config, passes license/security review | Parser migration tests, dependency review, regression PASS |
| TASK-037 | Database-backed persistence | Backend + Architect | Task/Run/Tool/Cost records are transactionally stored with migration and rollback notes | Unit/integration tests, migration dry run, ADR update |
| TASK-038 | Production approval identity and audit | Security + Platform | High-risk approvals bind to authenticated approver identity and immutable audit records | Approval flow tests, audit export, security review |
| TASK-039 | Observability integration | SRE | Trace, cost, quality gates, and failed checks emit metrics/logs usable outside local files | Local adapter tests, dashboard/runbook update |
| TASK-040 | Minimal orchestration API | Backend + API reviewer | A stable API exposes task creation, run status, tool decision, and audit lookup boundaries | API contract, tests, compatibility notes |
| TASK-041 | Multi-project scale management | Architect + Delivery Manager | Template export/import has versioning, compatibility checks, and upgrade notes | Export/import tests, migration guide |

## Non-Goals For The Current Local Task

- No production deployment.
- No dependency installation.
- No real MCP package download.
- No external CI execution.
- No access to pilot repositories outside this workspace.
- No secret, token, cookie, or production data access.

## Recommended Execution Order

1. Treat current TASK-021 evidence as `SIMULATED_LOCAL_EQUIVALENT`, not production evidence.
2. Run `scripts/harness/completion-readiness.ps1 -Command Check -Root .` and confirm the verdict.
3. Resolve `TASK-033` by choosing a real low-risk pilot project and approving any required external access.
4. Execute the pilot onboarding checklist and archive the first real end-to-end run.
5. Enable remote CI and branch protection after local validation is stable.
