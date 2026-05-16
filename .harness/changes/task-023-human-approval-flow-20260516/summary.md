# Change Summary

## Goal

Implement a local Human-in-the-Loop approval flow skeleton.

## Current Phase

Done

## Decisions

- Persist approval records as local JSON under `.harness/runs/<run-id>/approvals/`.
- Exercise approval behavior through Tool Registry validation without executing high-risk tools.

## Risks

- Local records are not a real production approval system.

## Status

Started at 2026-05-16 16:09.

Completed after approval flow self-test and aggregate regression passed.
