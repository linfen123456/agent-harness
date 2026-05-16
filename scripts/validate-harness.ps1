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
    @("docs/README.md", "docs index"),
    @("docs/planning/ai-development-progress-plan.md", "AI progress plan"),
    @("docs/planning/current-execution-plan.md", "current execution plan"),
    @("docs/planning/execution-plan.md", "execution plan"),
    @("docs/planning/implementation-runbook.md", "implementation runbook"),
    @("docs/testing/regression-checklist.md", "regression checklist"),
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
