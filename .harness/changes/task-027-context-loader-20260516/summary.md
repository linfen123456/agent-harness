# Change Summary

## Goal

Implement a local Context Loader skeleton.

## Current Phase

Done

## Decisions

- Use deterministic local file lists for L1/L2/L3.
- Estimate tokens from UTF-8 text length.
- Keep all context sources inside the repository.

## Risks

- Static L3 loading is not semantic retrieval.

## Status

Started at 2026-05-16 18:05.

Completed after Context Loader self-test, Dry Run, aggregate regression and baseline validation passed.
