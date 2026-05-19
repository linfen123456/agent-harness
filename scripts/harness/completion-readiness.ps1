param(
    [ValidateSet("SelfTest", "Check")]
    [string]$Command = "SelfTest",

    [string]$Root = "."
)

$ErrorActionPreference = "Stop"

$completionReadinessCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/pilot-simulation-validation.ps1")

function Get-HarnessCompletionTableRows {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$RequiredPrefix
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Required readiness source not found: $Path"
    }

    $rows = @()
    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        $trimmed = $line.Trim()
        if ($trimmed.StartsWith($RequiredPrefix)) {
            $rows += ,@($trimmed.Trim("|").Split("|") | ForEach-Object { $_.Trim() })
        }
    }

    return @($rows)
}

function Get-HarnessCompletionTaskSummary {
    param([Parameter(Mandatory = $true)][string]$RootPath)

    $progressPath = Join-Path $RootPath "docs/planning/ai-development-progress-plan.md"
    $rows = Get-HarnessCompletionTableRows -Path $progressPath -RequiredPrefix "| TASK-"
    $statusCounts = [ordered]@{
        Pending = 0
        "In Progress" = 0
        Done = 0
        Blocked = 0
        Other = 0
    }

    foreach ($row in $rows) {
        if ($row.Count -lt 8) {
            continue
        }

        $status = [string]$row[4]
        if ($statusCounts.Contains($status)) {
            $statusCounts[$status] = [int]$statusCounts[$status] + 1
        } else {
            $statusCounts.Other = [int]$statusCounts.Other + 1
        }
    }

    return [ordered]@{
        total = $rows.Count
        status_counts = $statusCounts
    }
}

function Get-HarnessCompletionBlockedItems {
    param([Parameter(Mandatory = $true)][string]$RootPath)

    $currentPlanPath = Join-Path $RootPath "docs/planning/current-execution-plan.md"
    $rows = Get-HarnessCompletionTableRows -Path $currentPlanPath -RequiredPrefix "| TASK-"
    $blocked = @()
    foreach ($row in $rows) {
        if ($row.Count -ge 6 -and [string]$row[2] -eq "Blocked") {
            $blocked += [ordered]@{
                id = $row[0]
                title = $row[1]
                started_at = $row[3]
                evidence = $row[5]
            }
        }
    }

    return @($blocked)
}

function Test-HarnessCompletionRequiredArtifacts {
    param([Parameter(Mandatory = $true)][string]$RootPath)

    $required = @(
        "docs/planning/phase-4-completion-roadmap.md",
        "docs/planning/project-delivery-checklist.md",
        "docs/testing/regression-checklist.md",
        "scripts/harness/completion-readiness.ps1",
        "scripts/harness/pilot-simulation-validation.ps1",
        "scripts/harness/mcp-readiness.ps1",
        "scripts/harness/yaml-parser-readiness.ps1",
        "scripts/harness/operations-dashboard.ps1",
        ".github/workflows/harness-validation.yml"
    )

    $items = @()
    foreach ($relativePath in $required) {
        $path = Join-Path $RootPath $relativePath
        $items += [ordered]@{
            path = $relativePath
            exists = (Test-Path -LiteralPath $path)
        }
    }

    return @($items)
}

function Invoke-HarnessCompletionReadiness {
    param([string]$RootPath = $rootPath)

    $taskSummary = Get-HarnessCompletionTaskSummary -RootPath $RootPath
    $blockedItems = @(Get-HarnessCompletionBlockedItems -RootPath $RootPath)
    $requiredArtifacts = @(Test-HarnessCompletionRequiredArtifacts -RootPath $RootPath)
    $missingArtifacts = @($requiredArtifacts | Where-Object { -not $_.exists })
    $externalBlockedTask = @($blockedItems | Where-Object { $_.id -eq "TASK-021" })
    $pilotSimulation = Invoke-HarnessPilotSimulationValidation -RootPath $RootPath
    $pilotSimulationPassed = (
        $pilotSimulation.verdict -eq "PASS" -and
        $pilotSimulation.test_level -eq "SIMULATED_LOCAL_EQUIVALENT" -and
        -not $pilotSimulation.real_external_verified
    )

    $localGateReady = (
        [int]$taskSummary.status_counts.Done -ge 31 -and
        $missingArtifacts.Count -eq 0 -and
        ($externalBlockedTask.Count -ge 1 -or $pilotSimulationPassed)
    )

    $verdict = if ($pilotSimulationPassed -and $blockedItems.Count -eq 0) {
        "SIMULATED_PASS_REAL_EXTERNAL_PENDING"
    } elseif ($localGateReady -and $blockedItems.Count -gt 0) {
        "BLOCKED_EXTERNAL"
    } elseif ($localGateReady) {
        "READY_FOR_EXTERNAL_PILOT"
    } else {
        "INCOMPLETE"
    }

    return [ordered]@{
        generated_at = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        root = $RootPath
        verdict = $verdict
        local_readiness_ready = $localGateReady
        task_summary = [ordered]@{
            total = $taskSummary.total
            done = [int]$taskSummary.status_counts.Done
            in_progress = [int]$taskSummary.status_counts["In Progress"]
            blocked = [int]$taskSummary.status_counts.Blocked
            pending = [int]$taskSummary.status_counts.Pending
            other = [int]$taskSummary.status_counts.Other
        }
        blocked_items = @($blockedItems)
        pilot_simulation = $pilotSimulation
        required_artifacts = @($requiredArtifacts)
        missing_artifacts = @($missingArtifacts)
        external_approval_points = @(
            "Provide a real pilot project path, stack, build command, test command, and owner.",
            "Approve package download or provide preinstalled MCP server binaries before real MCP startup verification.",
            "Provide repository administration access or evidence for remote CI execution and branch protection.",
            "Approve dependency and license review before replacing the constrained YAML parser with a formal parser."
        )
        residual_risks = @(
            "Local scripts verify the harness skeleton and governance gates, not production runtime behavior.",
            "TASK-021 is complete only at simulated/local-equivalent level unless real_external_verified becomes true.",
            "Formal persistence, production identity-backed approvals, and observability backend integrations remain future hardening work."
        )
    }
}

function Invoke-HarnessCompletionReadinessSelfTest {
    param([string]$RootPath = $rootPath)

    $summary = Invoke-HarnessCompletionReadiness -RootPath $RootPath
    if (-not $summary.local_readiness_ready) {
        throw "Expected local readiness artifacts and TASK-021 simulated validation to be present."
    }
    if ($summary.verdict -notin @("BLOCKED_EXTERNAL", "SIMULATED_PASS_REAL_EXTERNAL_PENDING")) {
        throw "Expected completion readiness verdict to reflect external blocker or simulated-only completion."
    }
    if ($summary.missing_artifacts.Count -ne 0) {
        throw "Expected no missing readiness artifacts."
    }
    if ($summary.pilot_simulation.verdict -ne "PASS") {
        throw "Expected TASK-021 simulated validation to pass."
    }

    Write-Host "Completion readiness self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($completionReadinessCommand) {
        "SelfTest" {
            Invoke-HarnessCompletionReadinessSelfTest -RootPath $rootPath
        }
        "Check" {
            Invoke-HarnessCompletionReadiness -RootPath $rootPath | ConvertTo-Json -Depth 10
        }
    }
}
