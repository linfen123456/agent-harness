param(
    [string]$Root = "."
)

$ErrorActionPreference = "Stop"

$rootPath = (Resolve-Path -Path $Root).Path
$failures = New-Object System.Collections.Generic.List[string]

function Test-RequiredPath {
    param(
        [string]$RelativePath,
        [string]$Description
    )

    $path = Join-Path $rootPath $RelativePath
    if (-not (Test-Path -LiteralPath $path)) {
        $failures.Add("Missing ${Description}: $RelativePath")
    }
}

function Test-FileNotEmpty {
    param(
        [string]$RelativePath,
        [string]$Description
    )

    $path = Join-Path $rootPath $RelativePath
    if (-not (Test-Path -LiteralPath $path)) {
        $failures.Add("Missing ${Description}: $RelativePath")
        return
    }

    $item = Get-Item -LiteralPath $path
    if ($item.Length -le 0) {
        $failures.Add("Empty ${Description}: $RelativePath")
    }
}

function Test-YamlLooksValid {
    param(
        [string]$RelativePath,
        [string[]]$RequiredPatterns
    )

    $path = Join-Path $rootPath $RelativePath
    if (-not (Test-Path -LiteralPath $path)) {
        $failures.Add("Missing YAML file: $RelativePath")
        return
    }

    $content = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    foreach ($pattern in $RequiredPatterns) {
        if ($content -notmatch $pattern) {
            $failures.Add("YAML file $RelativePath does not contain required pattern: $pattern")
        }
    }
}

$requiredFiles = @(
    @("AGENTS.md", "Agent operating guide"),
    @("README.md", "root README"),
    @(".github/workflows/harness-validation.yml", "GitHub Actions harness validation workflow"),
    @("docs/README.md", "docs index"),
    @("docs/planning/ai-development-progress-plan.md", "AI progress plan"),
    @("docs/planning/current-execution-plan.md", "current execution plan"),
    @("docs/planning/execution-plan.md", "execution plan"),
    @("docs/planning/implementation-runbook.md", "implementation runbook"),
    @("docs/planning/pilot-project-onboarding-guide.md", "pilot onboarding guide"),
    @("docs/planning/phase-4-completion-roadmap.md", "Phase 4 completion roadmap"),
    @("docs/testing/regression-checklist.md", "regression checklist"),
    @("scripts/create-pilot-onboarding-checklist.ps1", "pilot onboarding checklist script"),
    @("scripts/export-harness-template.ps1", "Harness template export script"),
    @("scripts/harness/state-machine.ps1", "MVP state machine script"),
    @("scripts/harness/tool-registry.ps1", "MVP tool registry script"),
    @("scripts/harness/mcp-config.ps1", "MVP MCP config script"),
    @("scripts/harness/eval-rules.ps1", "MVP eval rules script"),
    @("scripts/harness/eval-pipeline.ps1", "Eval Pipeline script"),
    @("scripts/harness/context-loader.ps1", "Context Loader script"),
    @("scripts/harness/operations-dashboard.ps1", "Operations dashboard script"),
    @("scripts/harness/completion-readiness.ps1", "Completion readiness script"),
    @("scripts/harness/pilot-simulation-validation.ps1", "Pilot simulation validation script"),
    @("scripts/harness/dry-run.ps1", "MVP dry run script"),
    @("scripts/harness/regression-check.ps1", "MVP regression check script"),
    @("scripts/harness/cost-budget.ps1", "MVP cost budget script"),
    @("scripts/harness/config-schema.ps1", "MVP config schema script"),
    @("scripts/harness/trace-archive.ps1", "MVP trace archive script"),
    @("scripts/harness/mcp-readiness.ps1", "MCP readiness script"),
    @("scripts/harness/local-store.ps1", "local persistence store script"),
    @("scripts/harness/approval-flow.ps1", "human approval flow script"),
    @("scripts/harness/yaml-parser-readiness.ps1", "YAML parser readiness script"),
    @(".harness/agents/owner.md", "Owner Agent definition"),
    @(".harness/rules/development-process.md", "development process rule"),
    @(".harness/rules/coding-standard.md", "coding standard rule"),
    @(".harness/rules/security-boundary.md", "security boundary rule"),
    @(".harness/skills/request-analysis/SKILL.md", "request analysis skill"),
    @(".harness/skills/coding/SKILL.md", "coding skill"),
    @(".harness/skills/expert-review/SKILL.md", "expert review skill"),
    @(".harness/skills/unit-test-write/SKILL.md", "unit test skill"),
    @(".harness/skills/deploy-verify/SKILL.md", "deploy verify skill"),
    @(".harness/mcp/registry.yaml", "MCP registry"),
    @(".harness/mcp/policies.yaml", "MCP policies"),
    @(".harness/evals/trajectory-rules/default-rules.yaml", "trajectory rules"),
    @(".harness/evals/datasets/mvp-regression.yaml", "MVP regression dataset")
)

foreach ($entry in $requiredFiles) {
    Test-FileNotEmpty -RelativePath $entry[0] -Description $entry[1]
}

$requiredDirs = @(
    @("docs/analysis", "analysis docs directory"),
    @("docs/architecture", "architecture docs directory"),
    @("docs/planning", "planning docs directory"),
    @("docs/testing", "testing docs directory"),
    @("docs/operations", "operations docs directory"),
    @("docs/decisions", "decisions docs directory"),
    @("scripts/harness", "MVP harness scripts directory"),
    @(".harness/changes", "changes directory"),
    @(".harness/evals/datasets", "eval datasets directory"),
    @(".harness/evals/trajectory-rules", "trajectory rules directory")
)

foreach ($entry in $requiredDirs) {
    Test-RequiredPath -RelativePath $entry[0] -Description $entry[1]
}

Test-YamlLooksValid -RelativePath ".harness/mcp/registry.yaml" -RequiredPatterns @("servers:", "chrome-devtools:", "playwright:")
Test-YamlLooksValid -RelativePath ".harness/mcp/policies.yaml" -RequiredPatterns @("policies:", "action:")
Test-YamlLooksValid -RelativePath ".harness/evals/trajectory-rules/default-rules.yaml" -RequiredPatterns @("rules:", "severity:")
Test-YamlLooksValid -RelativePath ".harness/evals/datasets/mvp-regression.yaml" -RequiredPatterns @("cases:", "id:")
Test-YamlLooksValid -RelativePath ".github/workflows/harness-validation.yml" -RequiredPatterns @("push:", "pull_request:", "workflow_dispatch:", "permissions:", "contents: read", "windows-latest", "scripts\\validate-harness.ps1", "scripts\\harness\\regression-check.ps1")

$selfTestScripts = @(
    @{ Path = "scripts/export-harness-template.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/state-machine.ps1"; Args = @("-Command", "SelfTest") },
    @{ Path = "scripts/harness/tool-registry.ps1"; Args = @("-Command", "SelfTest") },
    @{ Path = "scripts/harness/mcp-config.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/eval-rules.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/eval-pipeline.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/context-loader.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/operations-dashboard.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/completion-readiness.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/pilot-simulation-validation.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/cost-budget.ps1"; Args = @("-Command", "SelfTest") },
    @{ Path = "scripts/harness/config-schema.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/trace-archive.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/mcp-readiness.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/local-store.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/approval-flow.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/yaml-parser-readiness.ps1"; Args = @("-Command", "SelfTest", "-Root", $rootPath) },
    @{ Path = "scripts/harness/regression-check.ps1"; Args = @("-Root", $rootPath, "-RunId", "validate-regression-check") }
)

foreach ($script in $selfTestScripts) {
    $scriptPath = Join-Path $rootPath $script.Path
    try {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath @($script.Args) | Out-Null
    } catch {
        $failures.Add("Self-test failed for $($script.Path): $($_.Exception.Message)")
    }
}

if ($failures.Count -gt 0) {
    Write-Host "Harness validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Harness validation passed." -ForegroundColor Green
Write-Host "Checked root: $rootPath"
Write-Host "Checked files: $($requiredFiles.Count)"
Write-Host "Checked directories: $($requiredDirs.Count)"
