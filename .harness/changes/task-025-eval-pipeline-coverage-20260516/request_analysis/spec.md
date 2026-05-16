# Spec: TASK-025 Eval Pipeline Coverage

## Objective

Strengthen the local Eval Pipeline so new Hardening capabilities are represented in regression data and checked by an explicit pipeline gate.

## Background

The current Eval dataset covers five MVP scenarios. Recent Hardening work added local persistence, approval flow, MCP readiness blockers and YAML parser readiness, but these scenarios are not yet represented as dataset cases with a dedicated pipeline check.

## In Scope

- Add Eval dataset cases for persistence, approval, MCP readiness, YAML parser readiness and cost budget fuse.
- Add a local Eval Pipeline script that validates case uniqueness and required scenario coverage.
- Verify deterministic trajectory rules still catch the required violation classes.
- Add the pipeline check to aggregate regression and baseline validation.

## Out of Scope

- LLM-as-Judge execution.
- External CI integration.
- Real MCP server startup.
- Network or package dependency installation.

## Impact Analysis

- New script: `scripts/harness/eval-pipeline.ps1`.
- Updated Eval dataset: `.harness/evals/datasets/mvp-regression.yaml`.
- Updated validation and regression scripts.
- Updated TASK-025 change archive and progress records.

## Acceptance Criteria

- Eval dataset contains required MVP and Hardening case IDs.
- Case IDs are unique and all cases contain type and goal.
- Pipeline self-test passes locally.
- Aggregate regression includes Eval Pipeline coverage.
- Baseline validation passes.

## Risks

- Pipeline remains deterministic and does not replace human or LLM review for semantic quality.
- LLM-as-Judge remains future work.

## Open Questions

- LLM-as-Judge prompt and provider remain deferred until model/provider policy exists.
