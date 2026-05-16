# Change Summary

## Goal

Implement a local persistence skeleton for Task, Run, Tool Call and Cost records.

## Current Phase

Done

## Decisions

- Use JSONL records under `.harness/runs/<run-id>/store/` as the local database substitute.
- Keep runtime artifacts ignored by Git.
- Add deterministic self-tests and regression coverage instead of committing generated data.

## Risks

- Local JSONL does not provide transactional guarantees.
- Real database-backed storage remains future Hardening work.

## Status

Started at 2026-05-16 16:03.

Completed after local store self-test and aggregate regression passed.
