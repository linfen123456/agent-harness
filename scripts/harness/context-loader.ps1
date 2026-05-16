param(
    [ValidateSet("SelfTest", "Load")]
    [string]$Command = "SelfTest",

    [string]$Root = ".",
    [ValidateSet("CONTEXT_LOADING", "REQUIREMENT_ANALYSIS", "PLAN_REVIEW", "EXECUTING", "CODE_REVIEW", "TEST_WRITING", "TEST_REVIEW", "CI_VERIFYING", "DEPLOY_VERIFYING", "USER_CONFIRMING")]
    [string]$Phase = "REQUIREMENT_ANALYSIS",
    [string]$Topic = "planning",
    [int]$TokenBudget = 24000
)

$ErrorActionPreference = "Stop"

$contextLoaderCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path

function Test-HarnessContextSensitivePath {
    param([Parameter(Mandatory = $true)][string]$RelativePath)

    $normalized = $RelativePath.Replace("\", "/")
    $leaf = Split-Path -Leaf $normalized
    if ($normalized -like ".env" -or $normalized -like ".env.*" -or $leaf -like "*.pem" -or $leaf -like "*.key" -or $normalized -like "*secret*" -or $normalized -like "*token*") {
        return $true
    }
    if ($normalized.StartsWith(".harness/runs/")) {
        return $true
    }
    return $false
}

function Resolve-HarnessContextPath {
    param(
        [Parameter(Mandatory = $true)][string]$RootPath,
        [Parameter(Mandatory = $true)][string]$RelativePath
    )

    if (Test-HarnessContextSensitivePath -RelativePath $RelativePath) {
        throw "Sensitive or runtime context path is not allowed: $RelativePath"
    }

    $fullPath = Join-Path $RootPath $RelativePath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        throw "Context file not found: $RelativePath"
    }

    $resolved = (Resolve-Path -LiteralPath $fullPath).Path
    if (-not $resolved.StartsWith($RootPath, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Context file escapes root: $RelativePath"
    }

    return $resolved
}

function Get-HarnessContextFileVersion {
    param([Parameter(Mandatory = $true)][string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        return ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace("-", "").ToLowerInvariant().Substring(0, 12)
    } finally {
        $sha.Dispose()
    }
}

function Estimate-HarnessContextTokens {
    param([string]$Content)

    return [int][Math]::Ceiling($Content.Length / 3.0)
}

function New-HarnessContextDocument {
    param(
        [Parameter(Mandatory = $true)][string]$RootPath,
        [Parameter(Mandatory = $true)][string]$RelativePath,
        [ValidateSet("L1", "L2", "L3")][string]$Tier,
        [Parameter(Mandatory = $true)][string]$Reason,
        [Parameter(Mandatory = $true)][string]$SourceType
    )

    $path = Resolve-HarnessContextPath -RootPath $RootPath -RelativePath $RelativePath
    $content = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    $lines = @(Get-Content -LiteralPath $path -Encoding UTF8)

    return [pscustomobject][ordered]@{
        tier = $Tier
        source_path = $RelativePath.Replace("\", "/")
        source_type = $SourceType
        reason = $Reason
        version = Get-HarnessContextFileVersion -Path $path
        char_count = $content.Length
        line_count = $lines.Count
        estimated_tokens = Estimate-HarnessContextTokens -Content $content
        estimated = $true
    }
}

function Get-HarnessContextL1Paths {
    return @(
        @{ Path = "AGENTS.md"; Reason = "repository operating guide"; Type = "rule" },
        @{ Path = "docs/planning/current-execution-plan.md"; Reason = "current execution source of truth"; Type = "planning" },
        @{ Path = "docs/planning/ai-development-progress-plan.md"; Reason = "global progress source of truth"; Type = "planning" },
        @{ Path = ".harness/agents/owner.md"; Reason = "owner agent role and workflow"; Type = "agent" },
        @{ Path = ".harness/rules/development-process.md"; Reason = "development process rule"; Type = "rule" },
        @{ Path = ".harness/rules/security-boundary.md"; Reason = "security boundary rule"; Type = "rule" },
        @{ Path = ".harness/rules/coding-standard.md"; Reason = "coding standard rule"; Type = "rule" }
    )
}

function Get-HarnessContextL2Paths {
    param([string]$CurrentPhase)

    switch ($CurrentPhase) {
        "REQUIREMENT_ANALYSIS" {
            return @(@{ Path = ".harness/skills/request-analysis/SKILL.md"; Reason = "phase skill for requirement analysis"; Type = "skill" })
        }
        "PLAN_REVIEW" {
            return @(@{ Path = ".harness/skills/expert-review/SKILL.md"; Reason = "phase skill for plan review"; Type = "skill" })
        }
        "EXECUTING" {
            return @(@{ Path = ".harness/skills/coding/SKILL.md"; Reason = "phase skill for coding"; Type = "skill" })
        }
        "CODE_REVIEW" {
            return @(@{ Path = ".harness/skills/expert-review/SKILL.md"; Reason = "phase skill for code review"; Type = "skill" })
        }
        "TEST_WRITING" {
            return @(@{ Path = ".harness/skills/unit-test-write/SKILL.md"; Reason = "phase skill for unit test writing"; Type = "skill" })
        }
        "TEST_REVIEW" {
            return @(@{ Path = ".harness/skills/expert-review/SKILL.md"; Reason = "phase skill for test review"; Type = "skill" })
        }
        "DEPLOY_VERIFYING" {
            return @(@{ Path = ".harness/skills/deploy-verify/SKILL.md"; Reason = "phase skill for deploy verification"; Type = "skill" })
        }
        default {
            return @()
        }
    }
}

function Get-HarnessContextL3Paths {
    param([string]$ContextTopic)

    $common = @(
        @{ Path = "docs/planning/execution-plan.md"; Reason = "execution plan support"; Type = "planning" },
        @{ Path = "docs/planning/implementation-runbook.md"; Reason = "implementation runbook support"; Type = "planning" }
    )

    switch ($ContextTopic) {
        "testing" {
            return @(
                @{ Path = "docs/testing/regression-checklist.md"; Reason = "regression checklist support"; Type = "testing" },
                @{ Path = "docs/testing/test-and-regression-plan.md"; Reason = "test plan support"; Type = "testing" }
            )
        }
        "architecture" {
            return @(
                @{ Path = "docs/architecture/high-level-design.md"; Reason = "high-level architecture support"; Type = "architecture" },
                @{ Path = "docs/architecture/detailed-design.md"; Reason = "detailed design support"; Type = "architecture" },
                @{ Path = "docs/decisions/ADR-001-agent-harness-architecture.md"; Reason = "architecture decision support"; Type = "decision" },
                @{ Path = "docs/decisions/ADR-002-yaml-configuration-parsing-strategy.md"; Reason = "configuration decision support"; Type = "decision" },
                @{ Path = "docs/decisions/ADR-003-local-persistence-strategy.md"; Reason = "persistence decision support"; Type = "decision" }
            )
        }
        "config" {
            return @(
                @{ Path = ".harness/mcp/registry.yaml"; Reason = "MCP registry support"; Type = "config" },
                @{ Path = ".harness/mcp/policies.yaml"; Reason = "MCP policy support"; Type = "config" },
                @{ Path = ".harness/evals/trajectory-rules/default-rules.yaml"; Reason = "Eval rules support"; Type = "config" },
                @{ Path = ".harness/evals/datasets/mvp-regression.yaml"; Reason = "Eval dataset support"; Type = "config" }
            )
        }
        default {
            return $common
        }
    }
}

function Invoke-HarnessContextLoad {
    param(
        [string]$RootPath = $rootPath,
        [string]$CurrentPhase = $Phase,
        [string]$ContextTopic = $Topic,
        [int]$Budget = $TokenBudget
    )

    if ($Budget -le 0) {
        throw "Token budget must be positive."
    }

    $documents = @()
    foreach ($entry in Get-HarnessContextL1Paths) {
        $documents += New-HarnessContextDocument -RootPath $RootPath -RelativePath $entry.Path -Tier "L1" -Reason $entry.Reason -SourceType $entry.Type
    }
    foreach ($entry in Get-HarnessContextL2Paths -CurrentPhase $CurrentPhase) {
        $documents += New-HarnessContextDocument -RootPath $RootPath -RelativePath $entry.Path -Tier "L2" -Reason $entry.Reason -SourceType $entry.Type
    }
    foreach ($entry in Get-HarnessContextL3Paths -ContextTopic $ContextTopic) {
        $documents += New-HarnessContextDocument -RootPath $RootPath -RelativePath $entry.Path -Tier "L3" -Reason $entry.Reason -SourceType $entry.Type
    }

    $totalTokens = 0
    foreach ($document in $documents) {
        $totalTokens += [int]$document.estimated_tokens
    }

    $warnings = @()
    if ($totalTokens -gt $Budget) {
        $warnings += "token_budget_exceeded"
    }
    if ($warnings -contains "token_budget_exceeded") {
        throw "Context token budget exceeded: estimated=$totalTokens budget=$Budget"
    }

    return [ordered]@{
        phase = $CurrentPhase
        topic = $ContextTopic
        token_budget = $Budget
        total_estimated_tokens = $totalTokens
        estimated = $true
        within_budget = ($totalTokens -le $Budget)
        loaded_documents = $documents
        warnings = @($warnings)
    }
}

function Invoke-HarnessContextLoaderSelfTest {
    param([string]$RootPath = $rootPath)

    $requirement = Invoke-HarnessContextLoad -RootPath $RootPath -CurrentPhase "REQUIREMENT_ANALYSIS" -ContextTopic "planning" -Budget 50000
    if (-not ($requirement.loaded_documents | Where-Object { $_.source_path -eq ".harness/skills/request-analysis/SKILL.md" -and $_.tier -eq "L2" })) {
        throw "Expected requirement analysis context to load request-analysis skill."
    }
    if (-not ($requirement.loaded_documents | Where-Object { $_.source_path -eq ".harness/rules/security-boundary.md" -and $_.tier -eq "L1" })) {
        throw "Expected context to load security boundary in L1."
    }
    if ($requirement.total_estimated_tokens -le 0 -or -not $requirement.within_budget) {
        throw "Expected requirement analysis context to have positive tokens within self-test budget."
    }

    $executing = Invoke-HarnessContextLoad -RootPath $RootPath -CurrentPhase "EXECUTING" -ContextTopic "architecture" -Budget 50000
    if (-not ($executing.loaded_documents | Where-Object { $_.source_path -eq ".harness/skills/coding/SKILL.md" -and $_.tier -eq "L2" })) {
        throw "Expected executing context to load coding skill."
    }
    if (-not ($executing.loaded_documents | Where-Object { $_.source_path -eq "docs/architecture/detailed-design.md" -and $_.tier -eq "L3" })) {
        throw "Expected architecture topic to load detailed design in L3."
    }

    foreach ($reviewPhase in @("PLAN_REVIEW", "CODE_REVIEW", "TEST_REVIEW")) {
        $reviewContext = Invoke-HarnessContextLoad -RootPath $RootPath -CurrentPhase $reviewPhase -ContextTopic "planning" -Budget 50000
        if (-not ($reviewContext.loaded_documents | Where-Object { $_.source_path -eq ".harness/skills/expert-review/SKILL.md" -and $_.tier -eq "L2" })) {
            throw "Expected $reviewPhase context to load expert-review skill."
        }
    }

    $blockedOverBudget = $false
    try {
        Invoke-HarnessContextLoad -RootPath $RootPath -CurrentPhase "REQUIREMENT_ANALYSIS" -ContextTopic "planning" -Budget 1 | Out-Null
    } catch {
        $blockedOverBudget = $true
    }
    if (-not $blockedOverBudget) {
        throw "Expected over-budget context load to be rejected."
    }

    $blockedSensitivePath = $false
    try {
        Resolve-HarnessContextPath -RootPath $RootPath -RelativePath ".env" | Out-Null
    } catch {
        $blockedSensitivePath = $true
    }
    if (-not $blockedSensitivePath) {
        throw "Expected sensitive context path to be rejected."
    }

    Write-Host "Context loader self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($contextLoaderCommand) {
        "SelfTest" {
            Invoke-HarnessContextLoaderSelfTest -RootPath $rootPath
        }
        "Load" {
            Invoke-HarnessContextLoad -RootPath $rootPath -CurrentPhase $Phase -ContextTopic $Topic -Budget $TokenBudget | ConvertTo-Json -Depth 10
        }
    }
}
