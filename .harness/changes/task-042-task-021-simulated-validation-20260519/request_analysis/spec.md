# TASK-042 Specification

## Goal

Complete TASK-021 at a simulated/local-equivalent test level and mark the test degree explicitly.

## Scope

- Add a local simulated pilot/MCP/CI validation script.
- Mark TASK-021 as done with `test_level=SIMULATED_LOCAL_EQUIVALENT`.
- Keep real external coverage explicit as `none`.
- Integrate the simulation result into completion readiness and aggregate regression.
- Update planning docs and change archive.

## Non-Goals

- No real external pilot repository access.
- No package download or real MCP server process startup.
- No remote GitHub Actions execution.
- No production release evidence.

## Acceptance Criteria

- The simulation check returns `PASS`.
- The output includes `test_level`, `test_degree`, `simulated`, and `real_external_verified`.
- Completion readiness returns `SIMULATED_PASS_REAL_EXTERNAL_PENDING`.
- Regression covers the simulated TASK-021 result.
- Docs clearly state the test degree and limitations.
