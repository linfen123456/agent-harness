param(
    [ValidateSet("SelfTest", "Archive")]
    [string]$Command = "SelfTest",

    [string]$Root = ".",
    [string]$RunId = ("trace-archive-" + (Get-Date -Format "yyyyMMddHHmmss")),
    [string]$EventPath = ""
)

$ErrorActionPreference = "Stop"

$traceArchiveCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/cost-budget.ps1")

function Read-HarnessEvents {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Event file not found: $Path"
    }

    $events = @()
    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        if (-not [string]::IsNullOrWhiteSpace($line)) {
            $events += ($line | ConvertFrom-Json)
        }
    }

    if ($events.Count -eq 0) {
        throw "Event file contains no events: $Path"
    }

    return $events
}

function New-HarnessTraceSummary {
    param(
        [Parameter(Mandatory = $true)][object[]]$Events,
        [Parameter(Mandatory = $true)][string]$RunIdentifier,
        [Parameter(Mandatory = $true)][string]$SourceEventPath
    )

    $stateTransitions = @($Events | Where-Object { $_.event_type -eq "state_transition" })
    $toolCalls = @($Events | Where-Object { $_.event_type -eq "tool_call" })
    $evalResults = @($Events | Where-Object { $_.event_type -eq "eval_result" })
    $ciResults = @($Events | Where-Object { $_.event_type -eq "ci_result" })
    $runResults = @($Events | Where-Object { $_.event_type -eq "run_result" })
    $runVerdict = if ($runResults.Count -gt 0) { $runResults[-1].payload.verdict } else { "UNKNOWN" }

    $toolResultTokens = $toolCalls.Count * 250
    $cost = Measure-HarnessCost -Risk "medium" -InputTokenCount 1000 -OutputTokenCount 500 -ToolResultTokenCount $toolResultTokens -ElapsedMs 1200 -BudgetMicroUnits 10000

    return [ordered]@{
        run_id = $RunIdentifier
        source_event_path = $SourceEventPath
        generated_at = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        trace = [ordered]@{
            event_count = $Events.Count
            state_transition_count = $stateTransitions.Count
            tool_call_count = $toolCalls.Count
            eval_result_count = $evalResults.Count
            ci_result_count = $ciResults.Count
            verdict = $runVerdict
        }
        ci = [ordered]@{
            status = if ($ciResults.Count -gt 0) { $ciResults[-1].payload.ci_status } else { "UNKNOWN" }
            total_tests = if ($ciResults.Count -gt 0) { [int]$ciResults[-1].payload.total_tests } else { 0 }
            failed_tests = if ($ciResults.Count -gt 0) { [int]$ciResults[-1].payload.failed_tests } else { 0 }
        }
        eval = [ordered]@{
            passed = if ($evalResults.Count -gt 0) { [bool]$evalResults[-1].payload.passed } else { $false }
            finding_count = if ($evalResults.Count -gt 0) { [int]$evalResults[-1].payload.finding_count } else { -1 }
        }
        cost = $cost
    }
}

function Invoke-HarnessTraceArchive {
    param(
        [string]$RootPath = ".",
        [string]$RunIdentifier = $RunId,
        [string]$SourceEventPath = ""
    )

    if (-not $SourceEventPath) {
        $dryRunOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $RootPath "scripts/harness/dry-run.ps1") -Root $RootPath -RunId $RunIdentifier
        $dryRunJson = ($dryRunOutput | Out-String) | ConvertFrom-Json
        $SourceEventPath = $dryRunJson.event_path
    }

    $events = Read-HarnessEvents -Path $SourceEventPath
    $summary = New-HarnessTraceSummary -Events $events -RunIdentifier $RunIdentifier -SourceEventPath $SourceEventPath
    $runDir = Join-Path $RootPath ".harness/runs/$RunIdentifier"
    if (-not (Test-Path -LiteralPath $runDir)) {
        New-Item -ItemType Directory -Force -Path $runDir | Out-Null
    }

    $summaryPath = Join-Path $runDir "summary.json"
    $summary | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $summaryPath -Encoding UTF8

    return [ordered]@{
        verdict = if ($summary.trace.verdict -eq "PASS" -and $summary.eval.passed -and $summary.ci.failed_tests -eq 0) { "PASS" } else { "FAIL" }
        run_id = $RunIdentifier
        event_path = $SourceEventPath
        summary_path = $summaryPath
        event_count = $summary.trace.event_count
        total_cost_micros = $summary.cost.total_cost_micros
        budget_decision = $summary.cost.decision
    }
}

function Invoke-TraceArchiveSelfTest {
    param([string]$RootPath = ".")

    $result = Invoke-HarnessTraceArchive -RootPath $RootPath -RunIdentifier "trace-archive-self-test"
    if ($result.verdict -ne "PASS") {
        throw "Expected trace archive self-test to pass."
    }
    if (-not (Test-Path -LiteralPath $result.summary_path)) {
        throw "Expected trace archive summary to exist."
    }
    if ($result.event_count -lt 10) {
        throw "Expected archived trace to include Dry Run events."
    }

    Write-Host "Trace archive self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($traceArchiveCommand) {
        "SelfTest" {
            Invoke-TraceArchiveSelfTest -RootPath $rootPath
        }
        "Archive" {
            Invoke-HarnessTraceArchive -RootPath $rootPath -RunIdentifier $RunId -SourceEventPath $EventPath | ConvertTo-Json -Depth 8
        }
    }
}
