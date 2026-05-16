param(
    [ValidateSet("SelfTest", "Seed", "Summary")]
    [string]$Command = "SelfTest",

    [string]$Root = ".",
    [string]$RunId = ("local-store-" + (Get-Date -Format "yyyyMMddHHmmss")),
    [string]$TaskId = "TASK-LOCAL-STORE"
)

$ErrorActionPreference = "Stop"

$localStoreCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/cost-budget.ps1")

$Script:StoreEntities = @(
    @{ Name = "tasks"; Key = "task_id"; Required = @("task_id", "status", "created_at") },
    @{ Name = "runs"; Key = "run_id"; Required = @("run_id", "task_id", "status", "trace_id", "created_at") },
    @{ Name = "tool_calls"; Key = "tool_call_id"; Required = @("tool_call_id", "run_id", "task_id", "tool", "agent", "allowed", "risk_level", "created_at") },
    @{ Name = "cost_records"; Key = "cost_record_id"; Required = @("cost_record_id", "run_id", "task_id", "total_tokens", "total_cost_micros", "decision", "created_at") }
)

function Get-HarnessLocalStorePath {
    param(
        [Parameter(Mandatory = $true)][string]$RootPath,
        [Parameter(Mandatory = $true)][string]$RunIdentifier,
        [Parameter(Mandatory = $true)][string]$EntityName
    )

    return (Join-Path $RootPath ".harness/runs/$RunIdentifier/store/$EntityName.jsonl")
}

function Initialize-HarnessLocalStore {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId
    )

    $storeDir = Join-Path $RootPath ".harness/runs/$RunIdentifier/store"
    if (-not (Test-Path -LiteralPath $storeDir)) {
        New-Item -ItemType Directory -Force -Path $storeDir | Out-Null
    }

    foreach ($entity in $Script:StoreEntities) {
        $path = Get-HarnessLocalStorePath -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName $entity.Name
        if (-not (Test-Path -LiteralPath $path)) {
            New-Item -ItemType File -Force -Path $path | Out-Null
        }
    }

    return $storeDir
}

function Read-HarnessLocalStoreRecords {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [Parameter(Mandatory = $true)][string]$EntityName
    )

    $path = Get-HarnessLocalStorePath -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName $EntityName
    if (-not (Test-Path -LiteralPath $path)) {
        return @()
    }

    $records = @()
    foreach ($line in Get-Content -LiteralPath $path -Encoding UTF8) {
        if (-not [string]::IsNullOrWhiteSpace($line)) {
            $records += ($line | ConvertFrom-Json)
        }
    }

    return @($records)
}

function Write-HarnessLocalStoreRecord {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [Parameter(Mandatory = $true)][string]$EntityName,
        [Parameter(Mandatory = $true)][string]$KeyName,
        [Parameter(Mandatory = $true)][object]$Record
    )

    Initialize-HarnessLocalStore -RootPath $RootPath -RunIdentifier $RunIdentifier | Out-Null
    $path = Get-HarnessLocalStorePath -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName $EntityName
    $recordKey = [string]$Record.$KeyName
    if ([string]::IsNullOrWhiteSpace($recordKey)) {
        throw "Record for $EntityName is missing key $KeyName."
    }

    $records = @(Read-HarnessLocalStoreRecords -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName $EntityName | Where-Object { [string]$_.$KeyName -ne $recordKey })
    $records += $Record
    $jsonLines = @($records | ForEach-Object { $_ | ConvertTo-Json -Compress -Depth 12 })
    Set-Content -LiteralPath $path -Encoding UTF8 -Value $jsonLines
}

function Assert-HarnessLocalStoreRecord {
    param(
        [Parameter(Mandatory = $true)][object]$Record,
        [Parameter(Mandatory = $true)][string[]]$RequiredFields,
        [Parameter(Mandatory = $true)][string]$EntityName
    )

    foreach ($field in $RequiredFields) {
        if ($null -eq $Record.$field -or [string]::IsNullOrWhiteSpace([string]$Record.$field)) {
            throw "Invalid $EntityName record: missing $field."
        }
    }
}

function Invoke-HarnessLocalStoreSeed {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [string]$TaskIdentifier = $TaskId
    )

    Initialize-HarnessLocalStore -RootPath $RootPath -RunIdentifier $RunIdentifier | Out-Null
    $createdAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    $traceId = "trace-$RunIdentifier"
    $cost = Measure-HarnessCost -Risk "medium" -InputTokenCount 1000 -OutputTokenCount 500 -ToolResultTokenCount 500 -ElapsedMs 1500 -BudgetMicroUnits 12000

    $task = [pscustomobject][ordered]@{
        task_id = $TaskIdentifier
        tenant_id = "local"
        project_id = "agent-harness"
        status = "DONE"
        created_at = $createdAt
        payload_json = @{ objective = "local persistence self-test" }
        trace_id = $traceId
    }
    Write-HarnessLocalStoreRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName "tasks" -KeyName "task_id" -Record $task

    $run = [pscustomobject][ordered]@{
        run_id = $RunIdentifier
        task_id = $TaskIdentifier
        tenant_id = "local"
        project_id = "agent-harness"
        status = "PASS"
        created_at = $createdAt
        payload_json = @{ source = "local-store-seed" }
        trace_id = $traceId
    }
    Write-HarnessLocalStoreRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName "runs" -KeyName "run_id" -Record $run

    $toolCalls = @(
        [pscustomobject][ordered]@{
            tool_call_id = "$RunIdentifier-tool-read"
            run_id = $RunIdentifier
            task_id = $TaskIdentifier
            tool = "file_read"
            agent = "ReviewerAgent"
            allowed = $true
            risk_level = "low"
            created_at = $createdAt
            payload_json = @{ target = "docs/README.md"; reason = "allowed" }
            trace_id = $traceId
        },
        [pscustomobject][ordered]@{
            tool_call_id = "$RunIdentifier-tool-budget"
            run_id = $RunIdentifier
            task_id = $TaskIdentifier
            tool = "cost_estimate"
            agent = "OwnerAgent"
            allowed = $true
            risk_level = "medium"
            created_at = $createdAt
            payload_json = @{ decision = $cost.decision }
            trace_id = $traceId
        }
    )
    foreach ($toolCall in $toolCalls) {
        Write-HarnessLocalStoreRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName "tool_calls" -KeyName "tool_call_id" -Record $toolCall
    }

    $costRecord = [pscustomobject][ordered]@{
        cost_record_id = "$RunIdentifier-cost"
        run_id = $RunIdentifier
        task_id = $TaskIdentifier
        model = $cost.model
        total_tokens = $cost.total_tokens
        total_cost_micros = $cost.total_cost_micros
        decision = $cost.decision
        created_at = $createdAt
        payload_json = $cost
        trace_id = $traceId
    }
    Write-HarnessLocalStoreRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName "cost_records" -KeyName "cost_record_id" -Record $costRecord

    return Get-HarnessLocalStoreSummary -RootPath $RootPath -RunIdentifier $RunIdentifier
}

function Get-HarnessLocalStoreSummary {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId
    )

    Initialize-HarnessLocalStore -RootPath $RootPath -RunIdentifier $RunIdentifier | Out-Null
    $data = @{}
    $duplicateKeys = @()

    foreach ($entity in $Script:StoreEntities) {
        $records = @(Read-HarnessLocalStoreRecords -RootPath $RootPath -RunIdentifier $RunIdentifier -EntityName $entity.Name)
        foreach ($record in $records) {
            Assert-HarnessLocalStoreRecord -Record $record -RequiredFields $entity.Required -EntityName $entity.Name
        }

        $keys = @($records | ForEach-Object { [string]$_.$($entity.Key) })
        $duplicateKeys += @($keys | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { "$($entity.Name):$($_.Name)" })
        $data[$entity.Name] = $records
    }

    $taskIds = @($data["tasks"] | ForEach-Object { [string]$_.task_id })
    $runIds = @($data["runs"] | ForEach-Object { [string]$_.run_id })
    $integrityFailures = @()

    foreach ($run in $data["runs"]) {
        if ($taskIds -notcontains [string]$run.task_id) {
            $integrityFailures += "run_missing_task:$($run.run_id)"
        }
    }

    foreach ($toolCall in $data["tool_calls"]) {
        if ($runIds -notcontains [string]$toolCall.run_id) {
            $integrityFailures += "tool_call_missing_run:$($toolCall.tool_call_id)"
        }
        if ($taskIds -notcontains [string]$toolCall.task_id) {
            $integrityFailures += "tool_call_missing_task:$($toolCall.tool_call_id)"
        }
    }

    foreach ($costRecord in $data["cost_records"]) {
        if ($runIds -notcontains [string]$costRecord.run_id) {
            $integrityFailures += "cost_missing_run:$($costRecord.cost_record_id)"
        }
        if ($taskIds -notcontains [string]$costRecord.task_id) {
            $integrityFailures += "cost_missing_task:$($costRecord.cost_record_id)"
        }
    }

    $totalCost = 0
    $totalTokens = 0
    foreach ($costRecord in $data["cost_records"]) {
        $totalCost += [int]$costRecord.total_cost_micros
        $totalTokens += [int]$costRecord.total_tokens
    }

    $valid = ($duplicateKeys.Count -eq 0 -and $integrityFailures.Count -eq 0)
    return [ordered]@{
        verdict = if ($valid) { "PASS" } else { "FAIL" }
        run_id = $RunIdentifier
        store_path = (Join-Path $RootPath ".harness/runs/$RunIdentifier/store")
        task_count = @($data["tasks"]).Count
        run_count = @($data["runs"]).Count
        tool_call_count = @($data["tool_calls"]).Count
        cost_record_count = @($data["cost_records"]).Count
        total_tokens = $totalTokens
        total_cost_micros = $totalCost
        duplicate_keys = @($duplicateKeys)
        integrity_failures = @($integrityFailures)
    }
}

function Invoke-HarnessLocalStoreSelfTest {
    param([string]$RootPath = $rootPath)

    $selfTestRunId = "local-store-self-test"
    $first = Invoke-HarnessLocalStoreSeed -RootPath $RootPath -RunIdentifier $selfTestRunId -TaskIdentifier "TASK-LOCAL-STORE-SELF-TEST"
    $second = Invoke-HarnessLocalStoreSeed -RootPath $RootPath -RunIdentifier $selfTestRunId -TaskIdentifier "TASK-LOCAL-STORE-SELF-TEST"

    if ($first.verdict -ne "PASS" -or $second.verdict -ne "PASS") {
        throw "Expected local store self-test summaries to pass."
    }
    if ($second.task_count -ne 1 -or $second.run_count -ne 1 -or $second.tool_call_count -ne 2 -or $second.cost_record_count -ne 1) {
        throw "Expected local store upsert to keep deterministic record counts."
    }
    if ($second.total_tokens -le 0 -or $second.total_cost_micros -le 0) {
        throw "Expected local store cost totals to be positive."
    }

    Write-Host "Local store self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($localStoreCommand) {
        "SelfTest" {
            Invoke-HarnessLocalStoreSelfTest -RootPath $rootPath
        }
        "Seed" {
            Invoke-HarnessLocalStoreSeed -RootPath $rootPath -RunIdentifier $RunId -TaskIdentifier $TaskId | ConvertTo-Json -Depth 12
        }
        "Summary" {
            Get-HarnessLocalStoreSummary -RootPath $rootPath -RunIdentifier $RunId | ConvertTo-Json -Depth 12
        }
    }
}
