# ADR-003: Use Local JSONL Persistence for Hardening Skeleton

## Status

Accepted

## Date

2026-05-16

## Context

Phase 2 Hardening requires database-backed Task, Run, Tool Call and Cost storage. The repository currently needs a persistence skeleton that can run in a restricted local environment without package downloads, external services or database provisioning.

The existing Trace archive writes runtime events and summary JSON under `.harness/runs/`, but it does not model queryable Task, Run, Tool Call and Cost entities with relationship checks.

## Decision

Use local JSONL files under `.harness/runs/<run-id>/store/` as the Hardening persistence skeleton.

The local store models these entities:

- `tasks`
- `runs`
- `tool_calls`
- `cost_records`

Each entity has a stable primary key and is written with upsert semantics. Summary checks must validate:

- Required fields exist.
- Runs reference existing tasks.
- Tool calls reference existing runs and tasks.
- Cost records reference existing runs and tasks.
- Re-seeding the same run is idempotent.
- Token and cost totals can be aggregated.

## Alternatives Considered

### SQLite now

Pros:

- Closer to a real database.
- Supports relational constraints and SQL queries.

Cons:

- PowerShell does not provide built-in SQLite access.
- Adding a driver or CLI may require dependency installation or external tooling.
- This would complicate the current offline-friendly MVP.

Rejected for the current local skeleton. Reconsider once dependency and runtime packaging policies are approved.

### Continue with trace summaries only

Pros:

- Minimal implementation.
- Already exists.

Cons:

- Does not exercise entity relationships.
- Cannot validate idempotent persistence behavior.
- Leaves the Hardening storage model untested.

Rejected. The Hardening plan needs explicit Task/Run/Tool/Cost records.

### Use a production database immediately

Pros:

- Best match for future architecture.

Cons:

- Requires environment configuration, credentials and service access.
- Violates the current no-external-resource constraint.
- Adds operational risk before the storage contract is proven.

Rejected until a real pilot project and environment are authorized.

## Consequences

Positive:

- Works offline and requires no new dependency.
- Provides queryable local records and integrity checks.
- Preserves a clear migration path to SQLite or a production database.

Negative:

- No transactional guarantees.
- No concurrent writer support.
- JSONL schema evolution is manual until formal migrations exist.

## Migration Triggers

Migrate to SQLite or a production database when any of these become true:

- Multiple concurrent runs need to write the same persistence store.
- Query requirements exceed simple per-run aggregation.
- External CI can provision approved runtime dependencies.
- A real pilot project needs retained history across runs.
- Tenant/project isolation needs stronger enforcement than local files.

## Follow-up

- Keep `scripts/harness/local-store.ps1` in baseline validation.
- Add database migration and schema ADR before replacing the local store.
- Keep generated store artifacts under ignored `.harness/runs/`.
