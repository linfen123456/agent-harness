# Spec: TASK-026 Harness Template Export

## Objective

Prepare a local Harness template export skeleton for future multi-project onboarding.

## Background

The repository has a reusable `.harness/` template and pilot onboarding guide. To support multi-project adoption safely, the system needs a local export manifest and copy plan that can be reviewed before any external project is modified.

## In Scope

- Add a script that scans `.harness/` template files.
- Generate a local manifest and copy plan under `.harness/runs/<run-id>/template-export/`.
- Exclude runtime artifacts and change history from template export.
- Add self-test, regression and baseline validation coverage.

## Out of Scope

- Copying files to another project.
- Modifying repositories outside `D:\IdeaProjects\ai\agent-harness`.
- Network, package installation or external CI integration.

## Impact Analysis

- New script: `scripts/export-harness-template.ps1`.
- Updated regression and validation scripts.
- Updated docs and TASK-026 change archive.

## Acceptance Criteria

- Template export manifest includes rules, skills, MCP and Eval template files.
- Runtime `.harness/runs/` and `.harness/changes/` are excluded.
- Copy plan explicitly states that external project writes require separate authorization.
- Aggregate regression and baseline validation pass.

## Risks

- Generated manifest is a plan, not proof that a target project can consume the template.
- Real multi-project onboarding remains blocked until target project details are provided.

## Open Questions

- Target project path and stack remain external inputs.
