param(
    [ValidateSet("SelfTest", "Summary")]
    [string]$Command = "SelfTest",

    [string]$Root = ".",
    [int]$RecentLimit = 5
)

$ErrorActionPreference = "Stop"

$operationsDashboardCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path

function Get-HarnessMarkdownTableRows {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$RequiredPrefix
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Required dashboard source not found: $Path"
    }

    $rows = @()
    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        $trimmed = $line.Trim()
        if ($trimmed.StartsWith($RequiredPrefix)) {
            $columns = @($trimmed.Trim("|").Split("|") | ForEach-Object { $_.Trim() })
            $rows += ,$columns
        }
    }
    return @($rows)
}

function Get-HarnessProgressMetrics {
    param([Parameter(Mandatory = $true)][string]$RootPath)

    $progressPath = Join-Path $RootPath "docs/planning/ai-development-progress-plan.md"
    $rows = Get-HarnessMarkdownTableRows -Path $progressPath -RequiredPrefix "| TASK-"
    $statusCounts = [ordered]@{
        Pending = 0
        "In Progress" = 0
        Done = 0
        Blocked = 0
        Other = 0
    }

    $latestTask = $null
    foreach ($row in $rows) {
        if ($row.Count -lt 8) {
            continue
        }

        $status = [string]$row[4]
        if ($statusCounts.Contains($status)) {
            $statusCounts[$status] = [int]$statusCounts[$status] + 1
        } else {
            $statusCounts["Other"] = [int]$statusCounts["Other"] + 1
        }

        $latestTask = [ordered]@{
            id = $row[0]
            name = $row[1]
            phase = $row[2]
            priority = $row[3]
            status = $status
            started_at = $row[5]
            completed_at = $row[6]
            artifact = $row[7]
        }
    }

    return [ordered]@{
        total_tasks = $rows.Count
        status_counts = $statusCounts
        latest_task = $latestTask
    }
}

function Get-HarnessBlockedItems {
    param([Parameter(Mandatory = $true)][string]$RootPath)

    $currentPlanPath = Join-Path $RootPath "docs/planning/current-execution-plan.md"
    $rows = Get-HarnessMarkdownTableRows -Path $currentPlanPath -RequiredPrefix "| TASK-"
    $blocked = @()
    foreach ($row in $rows) {
        if ($row.Count -ge 6 -and [string]$row[2] -eq "Blocked") {
            $blocked += [ordered]@{
                id = $row[0]
                name = $row[1]
                started_at = $row[3]
                reason = $row[5]
            }
        }
    }
    return @($blocked)
}

function Get-HarnessRecentChanges {
    param(
        [Parameter(Mandatory = $true)][string]$RootPath,
        [int]$Limit = 5
    )

    $changesPath = Join-Path $RootPath ".harness/changes"
    if (-not (Test-Path -LiteralPath $changesPath)) {
        throw "Required changes directory not found: $changesPath"
    }

    $items = @(Get-ChildItem -LiteralPath $changesPath -Directory | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First $Limit)
    return @($items | ForEach-Object {
        [ordered]@{
            change_id = $_.Name
            relative_path = ".harness/changes/$($_.Name)"
            updated_at_utc = $_.LastWriteTimeUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")
            has_summary = (Test-Path -LiteralPath (Join-Path $_.FullName "summary.md"))
        }
    })
}

function Get-HarnessRecentRuns {
    param(
        [Parameter(Mandatory = $true)][string]$RootPath,
        [int]$Limit = 5
    )

    $runsPath = Join-Path $RootPath ".harness/runs"
    if (-not (Test-Path -LiteralPath $runsPath)) {
        return @()
    }

    $items = @(Get-ChildItem -LiteralPath $runsPath -Directory | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First $Limit)
    return @($items | ForEach-Object {
        $summaryPath = Join-Path $_.FullName "summary.json"
        $summary = $null
        if (Test-Path -LiteralPath $summaryPath) {
            $summary = Get-Content -LiteralPath $summaryPath -Raw -Encoding UTF8 | ConvertFrom-Json
        }

        [ordered]@{
            run_id = $_.Name
            relative_path = ".harness/runs/$($_.Name)"
            updated_at_utc = $_.LastWriteTimeUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")
            has_summary = ($null -ne $summary)
            verdict = if ($summary -and $summary.trace) { $summary.trace.verdict } else { "UNKNOWN" }
            event_count = if ($summary -and $summary.trace) { [int]$summary.trace.event_count } else { 0 }
        }
    })
}

function Invoke-HarnessOperationsDashboard {
    param(
        [string]$RootPath = $rootPath,
        [int]$Limit = $RecentLimit
    )

    if ($Limit -le 0) {
        throw "RecentLimit must be positive."
    }

    $progress = Get-HarnessProgressMetrics -RootPath $RootPath
    $blockedItems = @(Get-HarnessBlockedItems -RootPath $RootPath)
    $recentChanges = @(Get-HarnessRecentChanges -RootPath $RootPath -Limit $Limit)
    $recentRuns = @(Get-HarnessRecentRuns -RootPath $RootPath -Limit $Limit)

    return [ordered]@{
        generated_at = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        root = $RootPath
        progress = $progress
        blocked = [ordered]@{
            count = $blockedItems.Count
            items = @($blockedItems)
        }
        recent_changes = @($recentChanges)
        recent_runs = @($recentRuns)
        residual_risks = @(
            "External pilot onboarding remains blocked until project details and approvals are provided.",
            "Remote CI execution and branch protection are external repository administration tasks.",
            "Dashboard reads local repository files and runtime metadata only; it is not a production observability backend."
        )
    }
}

function Invoke-HarnessOperationsDashboardSelfTest {
    param([string]$RootPath = $rootPath)

    $summary = Invoke-HarnessOperationsDashboard -RootPath $RootPath -Limit 3
    if ($summary.progress.total_tasks -lt 20) {
        throw "Expected dashboard to include existing task progress rows."
    }
    if ([int]$summary.progress.status_counts.Done -lt 1) {
        throw "Expected dashboard to count done tasks."
    }
    if ($summary.blocked.count -lt 1) {
        throw "Expected dashboard to report blocked TASK-021."
    }
    if (-not ($summary.blocked.items | Where-Object { $_.id -eq "TASK-021" })) {
        throw "Expected dashboard blocked list to include TASK-021."
    }
    if (@($summary.recent_changes).Count -lt 1) {
        throw "Expected dashboard to report recent change archives."
    }
    if (@($summary.residual_risks).Count -lt 1) {
        throw "Expected dashboard to include residual risks."
    }

    Write-Host "Operations dashboard self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($operationsDashboardCommand) {
        "SelfTest" {
            Invoke-HarnessOperationsDashboardSelfTest -RootPath $rootPath
        }
        "Summary" {
            Invoke-HarnessOperationsDashboard -RootPath $rootPath -Limit $RecentLimit | ConvertTo-Json -Depth 12
        }
    }
}
