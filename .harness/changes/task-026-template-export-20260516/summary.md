# Change Summary

## Goal

Prepare a local Harness template export skeleton.

## Current Phase

Done

## Decisions

- Generate manifest and copy plan locally under `.harness/runs/`.
- Exclude runtime and change history directories from export.
- Do not write to external projects.

## Risks

- Real target project onboarding remains blocked by missing project input.

## Status

Started at 2026-05-16 16:30.

Completed after template export self-test and aggregate regression passed.
