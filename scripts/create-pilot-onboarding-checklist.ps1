param(
    [string]$ProjectName = "pilot-project",
    [string]$ProjectPath = "<project-root>",
    [string]$TechStack = "<tech-stack>",
    [string]$BuildCommand = "<build-command>",
    [string]$TestCommand = "<test-command>",
    [string]$Owner = "<project-owner>",
    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

function New-PilotOnboardingChecklist {
    param(
        [string]$Name,
        [string]$Path,
        [string]$Stack,
        [string]$Build,
        [string]$Test,
        [string]$ProjectOwner
    )

    return @"
# Pilot Project Onboarding Checklist

## Project

| Field | Value |
| --- | --- |
| Project name | $Name |
| Project path | $Path |
| Tech stack | $Stack |
| Owner | $ProjectOwner |
| Build command | ``$Build`` |
| Test command | ``$Test`` |

## Entry Criteria

- [ ] Project path exists and is a Git repository.
- [ ] Build command is known and can run locally or in CI.
- [ ] Test command is known and returns non-zero on failure.
- [ ] Project Owner can review generated `.harness` changes.
- [ ] No production write access is required for the first pilot.
- [ ] A low-risk pilot change is selected.

## Harness Initialization

- [ ] Copy `.harness/` template into the pilot project root.
- [ ] Replace `.harness/agents/owner.md` project context.
- [ ] Replace `.harness/rules/coding-standard.md` with project-specific standards.
- [ ] Review `.harness/rules/security-boundary.md` for sensitive paths and high-risk tools.
- [ ] Review `.harness/mcp/registry.yaml` and expose only required MCP tools.
- [ ] Review `.harness/evals/` and keep at least the MVP regression cases.

## Validation

- [ ] Run the target project's build command.
- [ ] Run the target project's test command.
- [ ] Run Harness validation:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\validate-harness.ps1
```

- [ ] Run a local Dry Run before the first real change.
- [ ] Confirm `.harness/changes/<change-id>/` contains spec, tasks, review, test, CI and deployment reports.

## Safety Review

- [ ] `.env`, tokens, cookies and key files are blocked.
- [ ] Production database access is disabled.
- [ ] Production deploy tools require human approval.
- [ ] Shell write operations require human approval.
- [ ] Browser/MCP output is treated as untrusted data.

## Pilot Completion Criteria

- [ ] One low-risk change completed end to end.
- [ ] Tests passed with test count greater than zero.
- [ ] Tool calls are auditable.
- [ ] Regression checks passed.
- [ ] Residual risks are recorded.
- [ ] Project Owner accepted the result.

## Residual Risks

- Real MCP Server startup depends on target environment package/network access.
- External CI setup depends on project-specific pipeline permissions.
- Cost dashboards and persistent Trace storage remain Hardening work unless separately implemented.
"@
}

$content = New-PilotOnboardingChecklist -Name $ProjectName -Path $ProjectPath -Stack $TechStack -Build $BuildCommand -Test $TestCommand -ProjectOwner $Owner

if ($OutputPath) {
    $parent = Split-Path -Parent $OutputPath
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }
    Set-Content -LiteralPath $OutputPath -Encoding UTF8 -Value $content
    Write-Host "Pilot onboarding checklist written to $OutputPath"
} else {
    Write-Output $content
}

