# TASK-028 Task Breakdown

| Step | Output | Files | Verification |
| --- | --- | --- | --- |
| Register task | TASK-028 marked In Progress | `docs/planning/*` | Review planning diff |
| Add workflow | GitHub Actions workflow | `.github/workflows/harness-validation.yml` | Validate YAML shape and commands |
| Add local guard | Workflow included in baseline validation | `scripts/validate-harness.ps1` | Run validation |
| Archive change | Required change reports | `.harness/changes/task-028-ci-workflow-20260516/` | Review archive files |
| Verify and close | Test/CI/deployment reports | `.harness/changes/task-028-ci-workflow-20260516/` | Run regression and validation |
