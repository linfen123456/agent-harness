# TASK-031 Task Breakdown

| Step | Output | Files | Verification |
| --- | --- | --- | --- |
| Inspect working tree | Classification of project content vs ignored artifacts | Git status and diff | `git status --short --ignored`, `git diff --stat` |
| Register task | TASK-031 marked In Progress | `docs/planning/*` | Planning diff |
| Normalize naming | `Agent Harness` used for project-name references | `README.md`, `docs/`, `.harness/changes/` | Search for the no-space project-name variant returns no matches |
| Update ignore hygiene | Common temp and patch leftovers ignored | `.gitignore` | `git status --short --ignored` |
| Verify and commit | Clean validated commit | Staged project content | `scripts/validate-harness.ps1`, `git status --short`, commit |
