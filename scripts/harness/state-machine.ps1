param(
    [ValidateSet("SelfTest", "Validate")]
    [string]$Command = "SelfTest",

    [string]$From,
    [string]$To,
    [string]$Reason = "success"
)

$ErrorActionPreference = "Stop"

$HarnessStates = @(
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
    "DONE",
    "FAILED",
    "CANCELLED",
    "WAITING_HUMAN"
)

$HarnessTransitions = @{
    CREATED              = @("CONTEXT_LOADING", "FAILED", "CANCELLED")
    CONTEXT_LOADING      = @("REQUIREMENT_ANALYSIS", "WAITING_HUMAN", "FAILED", "CANCELLED")
    REQUIREMENT_ANALYSIS = @("PLAN_REVIEW", "WAITING_HUMAN", "FAILED", "CANCELLED")
    PLAN_REVIEW          = @("EXECUTING", "REQUIREMENT_ANALYSIS", "FAILED", "CANCELLED")
    EXECUTING            = @("CODE_REVIEW", "EXECUTING", "FAILED", "CANCELLED")
    CODE_REVIEW          = @("TEST_WRITING", "EXECUTING", "FAILED", "CANCELLED")
    TEST_WRITING         = @("TEST_REVIEW", "TEST_WRITING", "FAILED", "CANCELLED")
    TEST_REVIEW          = @("CI_VERIFYING", "TEST_WRITING", "FAILED", "CANCELLED")
    CI_VERIFYING         = @("DEPLOY_VERIFYING", "EXECUTING", "TEST_WRITING", "FAILED", "CANCELLED")
    DEPLOY_VERIFYING     = @("USER_CONFIRMING", "EXECUTING", "FAILED", "CANCELLED")
    USER_CONFIRMING      = @("DONE", "WAITING_HUMAN", "FAILED", "CANCELLED")
    WAITING_HUMAN        = @("REQUIREMENT_ANALYSIS", "PLAN_REVIEW", "EXECUTING", "USER_CONFIRMING", "CANCELLED")
    DONE                 = @()
    FAILED               = @()
    CANCELLED            = @()
}

function Get-HarnessStates {
    return $HarnessStates
}

function Test-HarnessState {
    param([Parameter(Mandatory = $true)][string]$State)

    return $HarnessStates -contains $State
}

function Test-HarnessTransition {
    param(
        [Parameter(Mandatory = $true)][string]$FromState,
        [Parameter(Mandatory = $true)][string]$ToState
    )

    if (-not (Test-HarnessState -State $FromState)) {
        return $false
    }
    if (-not (Test-HarnessState -State $ToState)) {
        return $false
    }

    return $HarnessTransitions[$FromState] -contains $ToState
}

function New-HarnessEvent {
    param(
        [Parameter(Mandatory = $true)][string]$RunId,
        [Parameter(Mandatory = $true)][string]$TaskId,
        [Parameter(Mandatory = $true)][string]$Phase,
        [Parameter(Mandatory = $true)][string]$EventType,
        [hashtable]$Payload = @{}
    )

    return [ordered]@{
        timestamp  = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        run_id     = $RunId
        task_id    = $TaskId
        phase      = $Phase
        event_type = $EventType
        payload    = $Payload
    }
}

function Write-HarnessEvent {
    param(
        [Parameter(Mandatory = $true)][string]$EventPath,
        [Parameter(Mandatory = $true)][hashtable]$Event
    )

    $parent = Split-Path -Parent $EventPath
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }

    $json = $Event | ConvertTo-Json -Compress -Depth 8
    Add-Content -LiteralPath $EventPath -Encoding UTF8 -Value $json
}

function Invoke-StateMachineSelfTest {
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
        if (-not (Test-HarnessTransition -FromState $mainPath[$i] -ToState $mainPath[$i + 1])) {
            throw "Expected transition $($mainPath[$i]) -> $($mainPath[$i + 1]) to be valid."
        }
    }

    if (-not (Test-HarnessTransition -FromState "PLAN_REVIEW" -ToState "REQUIREMENT_ANALYSIS")) {
        throw "Expected plan review failure to return to requirement analysis."
    }

    if (Test-HarnessTransition -FromState "WAITING_HUMAN" -ToState "DONE") {
        throw "WAITING_HUMAN must not transition directly to DONE."
    }

    if (Test-HarnessTransition -FromState "CREATED" -ToState "DONE") {
        throw "CREATED must not transition directly to DONE."
    }

    Write-Host "State machine self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($Command) {
        "SelfTest" {
            Invoke-StateMachineSelfTest
        }
        "Validate" {
            if (-not $From -or -not $To) {
                throw "Validate requires -From and -To."
            }
            $valid = Test-HarnessTransition -FromState $From -ToState $To
            [ordered]@{
                from   = $From
                to     = $To
                reason = $Reason
                valid  = $valid
            } | ConvertTo-Json -Depth 4

            if (-not $valid) {
                exit 1
            }
        }
    }
}

