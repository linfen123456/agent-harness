# TASK-031 Spec

## Goal

Review the current working tree, keep project content, ignore local runtime or temporary artifacts, and make the project name consistently read `Agent Harness`.

## Background

The working tree contains documentation updates, change archive updates, a documentation file rename, and ignored local run artifacts. The user asked to classify uncommitted files, supplement ignore rules where appropriate, ensure the project name is no longer shortened to `Agent`, and commit the resulting project content.

## Impact Scope

- Root and docs markdown files that mention the project name.
- `.harness/changes/` archival documentation.
- `.gitignore` temporary/runtime artifact patterns.
- Planning progress records for this task.

## Out of Scope

- Changing code behavior.
- Renaming conceptual AI agent roles where `Agent` is the correct domain term.
- Reading secrets, `.env`, tokens, cookies, or production resources.

## Acceptance Criteria

- Untracked or modified files are classified before staging.
- Ignored runtime artifacts remain out of Git.
- Project-name references use `Agent Harness` where they refer to the project.
- Historical documentation rename is staged as project content.
- Harness validation passes before commit.

## Risks

- Over-replacing `Agent` could corrupt role names or domain terminology.
- Existing user edits in the working tree must be preserved and committed only when they are project content.

## Open Questions

None. The requested scope is actionable from local repository state.
