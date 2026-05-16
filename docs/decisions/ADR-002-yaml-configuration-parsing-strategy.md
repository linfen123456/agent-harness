# ADR-002: Use Constrained YAML Parsing for MVP Harness Configuration

## Status

Accepted

## Date

2026-05-16

## Context

The MVP Harness reads project configuration from:

- `.harness/mcp/registry.yaml`
- `.harness/mcp/policies.yaml`
- `.harness/evals/trajectory-rules/default-rules.yaml`
- `.harness/evals/datasets/mvp-regression.yaml`

TASK-013 implemented local PowerShell readers for these files without adding third-party dependencies. This kept the MVP runnable in restricted environments and avoided package installation or network access. The trade-off is that the readers are constrained to the current template shape and are not general-purpose YAML parsers.

The risk is silent misuse: future configuration changes could introduce YAML features or nested shapes that the constrained readers do not support.

## Decision

Use constrained YAML parsing for the current MVP, guarded by an explicit schema check.

The constrained parser may only be used for the current `.harness` templates and must fail fast when configuration moves outside the supported shape. A local schema checker must be part of the baseline validation gate.

Supported short-term scope:

- Simple maps.
- Lists of scalar values.
- One-level records under known top-level keys.
- Known nested `condition` keys for Eval rules.

Unsupported without a future parser migration:

- YAML anchors and aliases.
- Multi-document YAML.
- Complex quoted scalars spanning multiple lines.
- Arbitrary nested objects.
- Unknown top-level sections.
- Provider-specific dynamic config blocks.

## Alternatives Considered

### Add a third-party YAML parser now

Pros:

- Correct YAML semantics.
- Less custom parsing code.
- Easier future schema expansion.

Cons:

- Requires dependency management and possibly network/package access.
- Adds a runtime dependency before the target platform shape is fixed.
- Increases bootstrap complexity for the current local MVP.

Rejected for MVP. Reconsider during Hardening when the runtime packaging strategy is defined.

### Convert all configuration to JSON

Pros:

- Native parsing support in PowerShell.
- Strict syntax and predictable structure.

Cons:

- Less ergonomic for project-level `.harness` templates.
- Diverges from common MCP and policy configuration conventions.
- Requires rewriting existing templates and docs.

Rejected. YAML remains the project-facing configuration format.

### Keep constrained parser without schema guard

Pros:

- Smallest implementation.

Cons:

- Allows silent misconfiguration.
- Future agents may assume full YAML support incorrectly.
- Harder to audit parser limitations.

Rejected. Schema guard is required.

## Consequences

Positive:

- MVP remains dependency-free and offline-friendly.
- Parser limitations are explicit and auditable.
- Unsupported config shapes fail during `validate-harness.ps1`.

Negative:

- Parser logic remains custom code.
- Future schema changes require either schema checker updates or a parser migration.
- This is not a production-grade config loading strategy.

## Migration Triggers

Migrate to a formal YAML parser when any of the following occur:

- `.harness` configuration needs arbitrary nested objects.
- MCP Server config needs provider-specific dynamic blocks.
- Eval rules need richer conditions than the current deterministic keys.
- The Harness runtime packaging strategy supports approved dependencies.
- External CI or multi-project distribution requires full YAML compatibility.

## Follow-up

- Keep `scripts/harness/config-schema.ps1` in the baseline validation gate.
- Keep `scripts/harness/yaml-parser-readiness.ps1` in the baseline validation gate to make formal parser migration blockers explicit.
- Record any schema expansion in this ADR or a superseding ADR.
- During Hardening, evaluate a formal YAML parser for the target runtime.
