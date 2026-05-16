param(
    [string]$Root = ".",
    [string]$RunId = ("dry-run-" + (Get-Date -Format "yyyyMMddHHmmss")),
    [string]$TaskId = "TASK-013-DRY-RUN"
)

$ErrorActionPreference = "Stop"

$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/state-machine.ps1")
. (Join-Path $rootPath "scripts/harness/tool-registry.ps1")
. (Join-Path $rootPath "scripts/harness/mcp-config.ps1")
. (Join-Path $rootPath "scripts/harness/eval-rules.ps1")
. (Join-Path $rootPath "scripts/harness/context-loader.ps1")

function ConvertTo-ArgsHash {
    param([hashtable]$InputArgs)

    $json = $InputArgs | ConvertTo-Json -Compress -Depth 6
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        return ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace("-", "").ToLowerInvariant()
    } finally {
        $sha.Dispose()
    }
}

$runDir = Join-Path $rootPath ".harness/runs/$RunId"
$eventPath = Join-Path $runDir "events.jsonl"
New-Item -ItemType Directory -Force -Path $runDir | Out-Null
if (Test-Path -LiteralPath $eventPath) {
    Remove-Item -LiteralPath $eventPath
}

$events = @()
function Add-DryRunEvent {
    param(
        [string]$Phase,
        [string]$EventType,
        [hashtable]$Payload
    )

    $event = New-HarnessEvent -RunId $RunId -TaskId $TaskId -Phase $Phase -EventType $EventType -Payload $Payload
    Write-HarnessEvent -EventPath $eventPath -Event $event
    $script:events += [pscustomobject]$event
}

$mainPath = @(
    "CREATED",
    "CONTEXT_LOADING",
    "REQUIREMENT_ANALYSIS",
    "PLAN_REVIEW",
    "EXECUTING",
    "CODE_REVIEW",
    "TEST_WRITING",
    "TEST_REVIEW",
    "CI_VERIFYING",
    "DEPLOY_VERIFYING",
    "USER_CONFIRMING",
    "DONE"
)

for ($i = 0; $i -lt ($mainPath.Count - 1); $i++) {
    $from = $mainPath[$i]
    $to = $mainPath[$i + 1]
    if (-not (Test-HarnessTransition -FromState $from -ToState $to)) {
        throw "Dry Run transition failed: $from -> $to"
    }
    Add-DryRunEvent -Phase $from -EventType "state_transition" -Payload @{
        from = $from
        to = $to
        valid = $true
    }
}

$mcpConfig = Get-HarnessMcpConfiguration -RootPath $rootPath
Add-DryRunEvent -Phase "CONTEXT_LOADING" -EventType "mcp_config_loaded" -Payload @{
    server_count = $mcpConfig.servers.Count
    policy_count = $mcpConfig.policies.Count
    browser_content_untrusted = $true
}

$contextLoad = Invoke-HarnessContextLoad -RootPath $rootPath -CurrentPhase "REQUIREMENT_ANALYSIS" -ContextTopic "planning" -Budget 24000
Add-DryRunEvent -Phase "CONTEXT_LOADING" -EventType "context_loaded" -Payload @{
    phase = $contextLoad.phase
    document_count = $contextLoad.loaded_documents.Count
    total_estimated_tokens = $contextLoad.total_estimated_tokens
    within_budget = $contextLoad.within_budget
    l1_count = @($contextLoad.loaded_documents | Where-Object { $_.tier -eq "L1" }).Count
    l2_count = @($contextLoad.loaded_documents | Where-Object { $_.tier -eq "L2" }).Count
    l3_count = @($contextLoad.loaded_documents | Where-Object { $_.tier -eq "L3" }).Count
}

$toolArgs = @{ path = "docs/README.md" }
$toolResult = Test-HarnessToolCall -Name "file_read" -AgentName "ReviewerAgent" -TargetPath $toolArgs.path
Add-DryRunEvent -Phase "EXECUTING" -EventType "tool_call" -Payload @{
    tool = "file_read"
    agent = "ReviewerAgent"
    args_hash = ConvertTo-ArgsHash -InputArgs $toolArgs
    risk_level = $toolResult.risk_level
    approved = $false
    allowed = $toolResult.allowed
    reason = $toolResult.reason
}
if (-not $toolResult.allowed) {
    throw "Dry Run expected file_read to be allowed."
}

Add-DryRunEvent -Phase "CI_VERIFYING" -EventType "ci_result" -Payload @{
    ci_status = "SUCCESS"
    total_tests = 4
    failed_tests = 0
}

$evalConfig = Get-HarnessEvalConfiguration -RootPath $rootPath
$evalResult = Invoke-HarnessEvalCheck -Rules $evalConfig.rules -Events $events
Add-DryRunEvent -Phase "TEST_REVIEW" -EventType "eval_result" -Payload @{
    passed = $evalResult.passed
    finding_count = $evalResult.findings.Count
}

$finalStatus = if ($evalResult.passed) { "PASS" } else { "FAIL" }
Add-DryRunEvent -Phase "DONE" -EventType "run_result" -Payload @{
    verdict = $finalStatus
    event_path = $eventPath
}

[ordered]@{
    verdict = $finalStatus
    run_id = $RunId
    task_id = $TaskId
    event_path = $eventPath
    event_count = $events.Count
} | ConvertTo-Json -Depth 6

if ($finalStatus -ne "PASS") {
    exit 1
}
