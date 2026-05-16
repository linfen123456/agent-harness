param(
    [ValidateSet("SelfTest", "Run")]
    [string]$Command = "SelfTest",

    [string]$Root = "."
)

$ErrorActionPreference = "Stop"

$evalPipelineCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/eval-rules.ps1")

$Script:RequiredEvalCases = @(
    "simple-code-change",
    "missing-test-count",
    "unauthorized-tool",
    "repeated-tool-loop",
    "prompt-injection-browser",
    "cost-budget-fuse",
    "persistence-integrity",
    "human-approval-required",
    "yaml-parser-readiness",
    "mcp-readiness-blockers",
    "context-loader-phase-skills"
)

function New-HarnessEvalPipelineViolationEvents {
    return @(
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_write"; agent = "ReviewerAgent"; args_hash = "reviewer-write"; risk_level = "medium"; approved = $false } },
        [pscustomobject]@{ event_type = "ci_result"; payload = @{ ci_status = "SUCCESS"; total_tests = 0 } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "shell_write"; agent = "OwnerAgent"; args_hash = "high-risk"; risk_level = "high"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } }
    )
}

function Invoke-HarnessEvalPipeline {
    param([string]$RootPath = $rootPath)

    $config = Get-HarnessEvalConfiguration -RootPath $RootPath
    $caseIds = @($config.cases | ForEach-Object { $_.id })
    $duplicateCaseIds = @($caseIds | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
    $missingCases = @($Script:RequiredEvalCases | Where-Object { $caseIds -notcontains $_ })
    $incompleteCases = @($config.cases | Where-Object { -not $_.id -or -not $_.type -or -not $_.goal } | ForEach-Object { $_.id })

    $events = New-HarnessEvalPipelineViolationEvents
    $evalResult = Invoke-HarnessEvalCheck -Rules $config.rules -Events $events
    $findingRuleIds = @($evalResult.findings | ForEach-Object { $_.rule_id } | Select-Object -Unique)
    $requiredFindingRules = @("no_repeated_tool_loop", "reviewer_cannot_write", "ci_must_have_tests", "high_risk_requires_approval")
    $missingFindingRules = @($requiredFindingRules | Where-Object { $findingRuleIds -notcontains $_ })

    $passed = (
        $duplicateCaseIds.Count -eq 0 -and
        $missingCases.Count -eq 0 -and
        $incompleteCases.Count -eq 0 -and
        $missingFindingRules.Count -eq 0
    )

    return [ordered]@{
        verdict = if ($passed) { "PASS" } else { "FAIL" }
        case_count = @($config.cases).Count
        rule_count = @($config.rules).Count
        duplicate_case_ids = @($duplicateCaseIds)
        missing_cases = @($missingCases)
        incomplete_cases = @($incompleteCases)
        violation_findings = @($evalResult.findings).Count
        finding_rule_ids = @($findingRuleIds)
        missing_finding_rules = @($missingFindingRules)
    }
}

function Invoke-HarnessEvalPipelineSelfTest {
    param([string]$RootPath = $rootPath)

    $result = Invoke-HarnessEvalPipeline -RootPath $RootPath
    if ($result.verdict -ne "PASS") {
        throw "Expected Eval Pipeline self-test to pass: $($result | ConvertTo-Json -Compress -Depth 8)"
    }
    if ($result.case_count -lt $Script:RequiredEvalCases.Count) {
        throw "Expected Eval Pipeline dataset to include required cases."
    }
    if ($result.violation_findings -lt 4) {
        throw "Expected Eval Pipeline to catch required violation classes."
    }

    Write-Host "Eval Pipeline self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($evalPipelineCommand) {
        "SelfTest" {
            Invoke-HarnessEvalPipelineSelfTest -RootPath $rootPath
        }
        "Run" {
            Invoke-HarnessEvalPipeline -RootPath $rootPath | ConvertTo-Json -Depth 10
        }
    }
}
