# Spec: TASK-024 YAML Parser Readiness

## Objective

Add a local readiness evaluation for migrating from constrained YAML parsing to a formal YAML parser.

## Background

ADR-002 accepts constrained YAML parsing for the MVP and lists migration triggers. The repository needs a repeatable local check that confirms current templates remain within constrained parser support while making formal parser migration blockers explicit.

## In Scope

- Add a PowerShell readiness script for YAML parser migration.
- Reuse the existing schema check to verify current templates.
- Report migration blockers such as dependency approval, package source, license review and external CI.
- Add the readiness check to aggregate regression and baseline validation.
- Archive TASK-024 evidence.

## Out of Scope

- Installing a YAML parser dependency.
- Network package lookup or download.
- Rewriting existing YAML readers.
- External CI validation.

## Impact Analysis

- New script: `scripts/harness/yaml-parser-readiness.ps1`.
- Updated validation and regression scripts.
- Updated docs and task progress records.

## Acceptance Criteria

- Readiness check reports current constrained parser status as valid.
- Readiness check reports formal parser migration as not ready without external dependency approval.
- Regression gate records the readiness state as residual risk instead of failure.
- Baseline validation passes without network or package installation.

## Risks

- The readiness check is policy evidence, not a substitute for real parser integration tests.
- Actual dependency selection still needs approval and license/security review.

## Open Questions

- Final YAML parser package and runtime remain undecided until dependency approval exists.
