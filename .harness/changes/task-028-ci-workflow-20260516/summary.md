# Change Summary

## Goal

Add a repository-level GitHub Actions workflow for the local harness quality gate.

## Current Phase

Done

## Decisions

- Place the workflow in `.github/workflows/harness-validation.yml`, the standard GitHub Actions location.
- Use `windows-latest` because the repository validation and regression gates are PowerShell-first.
- Run only local, deterministic checks: `scripts/validate-harness.ps1` and `scripts/harness/regression-check.ps1`.
- Add the workflow itself to baseline validation so CI configuration drift is caught locally.

## Risks

- Remote GitHub Actions execution is not verified in this local environment.
- Branch protection and required status checks must be configured in GitHub outside this repository.

## Status

Started at 2026-05-16 18:40.

Completed at 2026-05-16 18:47 after aggregate regression and baseline harness validation passed.
