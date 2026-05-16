# Spec: TASK-027 Context Loader Skeleton

## Objective

Implement a local Context Loader skeleton that loads project rules, phase-specific skills and supporting documents with source tracking and token estimates.

## Background

The development task breakdown includes Context Loader as a core Harness component. The repository currently has rules, skills and planning documents, but no executable loader that proves phase-based context assembly and token budgeting.

## In Scope

- Add a PowerShell Context Loader script.
- Load L1 always-on context from repository and safety rules.
- Load L2 phase context from the matching `.harness/skills/*/SKILL.md`.
- Load L3 supporting planning and architecture documents with explicit sources.
- Estimate tokens and enforce a configurable local token budget.
- Add self-test, aggregate regression and baseline validation.

## Out of Scope

- Embedding search or vector retrieval.
- Summarization through an LLM.
- Reading secrets, `.env`, tokens or external project files.
- Network access or external context providers.

## Impact Analysis

- New script: `scripts/harness/context-loader.ps1`.
- Updated regression and validation scripts.
- Updated docs and TASK-027 change archive.

## Acceptance Criteria

- Requirement analysis phase loads `request-analysis` skill.
- Executing phase loads `coding` skill.
- Review phases load `expert-review` skill.
- Loaded documents include layer, reason, source path and token estimates.
- Sensitive paths are rejected.
- Aggregate regression and baseline validation pass.

## Risks

- Token estimates are approximate.
- L3 retrieval is static and local until a real retrieval layer exists.

## Open Questions

- Future LLM summarization and retrieval policy remain deferred.
