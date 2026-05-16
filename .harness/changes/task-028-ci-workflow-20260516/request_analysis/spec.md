# TASK-028 Spec

## Goal

Add a minimal CI workflow that runs the repository's existing local harness validation gates on push and pull request.

## Background

The harness already has local validation and regression scripts. The missing local deliverable is a versioned CI workflow definition that makes those checks repeatable in GitHub Actions.

## Impact Scope

- `.github/workflows/harness-validation.yml`
- `scripts/validate-harness.ps1`
- `docs/planning/current-execution-plan.md`
- `docs/planning/ai-development-progress-plan.md`
- `.harness/changes/task-028-ci-workflow-20260516/`

## Constraints

- Do not install dependencies or access external CI services from this environment.
- Do not add secrets or production deployment steps.
- Keep the workflow limited to local validation commands.

## Acceptance Criteria

- A GitHub Actions workflow exists under `.github/workflows/`.
- The workflow runs on `push`, `pull_request`, and manual dispatch.
- The workflow uses a Windows runner and executes harness validation plus aggregate regression.
- Local validation checks that the workflow exists and references the expected gates.
- Change archive and planning docs are updated.

## Risks

- Remote CI run status remains unverified until the repository is pushed to GitHub with Actions enabled.
- GitHub branch protection is an external repository setting and is out of scope for this local change.
