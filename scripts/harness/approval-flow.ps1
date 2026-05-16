param(
    [ValidateSet("SelfTest", "Request", "Approve", "Reject", "Status")]
    [string]$Command = "SelfTest",

    [string]$Root = ".",
    [string]$RunId = ("approval-flow-" + (Get-Date -Format "yyyyMMddHHmmss")),
    [string]$TaskId = "TASK-APPROVAL-FLOW",
    [string]$ApprovalId = "",
    [string]$ToolName = "shell_write",
    [string]$Agent = "OwnerAgent",
    [ValidateSet("low", "medium", "high")]
    [string]$RiskLevel = "high",
    [string]$Approver = "local-approver",
    [string]$Reason = "local approval self-test"
)

$ErrorActionPreference = "Stop"

$approvalFlowCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/tool-registry.ps1")

function Get-HarnessApprovalDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$RootPath,
        [Parameter(Mandatory = $true)][string]$RunIdentifier
    )

    return (Join-Path $RootPath ".harness/runs/$RunIdentifier/approvals")
}

function Get-HarnessApprovalPath {
    param(
        [Parameter(Mandatory = $true)][string]$RootPath,
        [Parameter(Mandatory = $true)][string]$RunIdentifier,
        [Parameter(Mandatory = $true)][string]$ApprovalIdentifier
    )

    return (Join-Path (Get-HarnessApprovalDirectory -RootPath $RootPath -RunIdentifier $RunIdentifier) "$ApprovalIdentifier.json")
}

function New-HarnessApprovalId {
    param(
        [Parameter(Mandatory = $true)][string]$RunIdentifier,
        [Parameter(Mandatory = $true)][string]$Tool,
        [Parameter(Mandatory = $true)][string]$AgentName
    )

    $raw = "$RunIdentifier|$Tool|$AgentName"
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($raw)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hash = ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace("-", "").ToLowerInvariant().Substring(0, 12)
        return "approval-$hash"
    } finally {
        $sha.Dispose()
    }
}

function Read-HarnessApprovalRecord {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [Parameter(Mandatory = $true)][string]$ApprovalIdentifier
    )

    $path = Get-HarnessApprovalPath -RootPath $RootPath -RunIdentifier $RunIdentifier -ApprovalIdentifier $ApprovalIdentifier
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Approval record not found: $ApprovalIdentifier"
    }

    return (Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json)
}

function Write-HarnessApprovalRecord {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [Parameter(Mandatory = $true)][object]$Record
    )

    $approvalDir = Get-HarnessApprovalDirectory -RootPath $RootPath -RunIdentifier $RunIdentifier
    if (-not (Test-Path -LiteralPath $approvalDir)) {
        New-Item -ItemType Directory -Force -Path $approvalDir | Out-Null
    }

    $path = Get-HarnessApprovalPath -RootPath $RootPath -RunIdentifier $RunIdentifier -ApprovalIdentifier $Record.approval_id
    $Record | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $path -Encoding UTF8
    return $path
}

function New-HarnessApprovalRequest {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [string]$TaskIdentifier = $TaskId,
        [string]$ApprovalIdentifier = "",
        [string]$Tool = $ToolName,
        [string]$AgentName = $Agent,
        [string]$Risk = $RiskLevel,
        [string]$RequestReason = $Reason
    )

    $id = if ($ApprovalIdentifier) { $ApprovalIdentifier } else { New-HarnessApprovalId -RunIdentifier $RunIdentifier -Tool $Tool -AgentName $AgentName }
    $now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    $record = [pscustomobject][ordered]@{
        approval_id = $id
        run_id = $RunIdentifier
        task_id = $TaskIdentifier
        tool = $Tool
        agent = $AgentName
        risk_level = $Risk
        status = "REQUESTED"
        requested_at = $now
        decided_at = $null
        approver = $null
        reason = $RequestReason
    }

    $path = Write-HarnessApprovalRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -Record $record
    return [ordered]@{
        approval_id = $id
        status = $record.status
        path = $path
        has_approval = $false
    }
}

function Set-HarnessApprovalDecision {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [Parameter(Mandatory = $true)][string]$ApprovalIdentifier,
        [ValidateSet("APPROVED", "REJECTED")][string]$Decision,
        [string]$ApproverName = $Approver
    )

    $record = Read-HarnessApprovalRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -ApprovalIdentifier $ApprovalIdentifier
    if ($record.status -notin @("REQUESTED", "APPROVED", "REJECTED")) {
        throw "Unsupported approval status: $($record.status)"
    }

    $record.status = $Decision
    $record.decided_at = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    $record.approver = $ApproverName
    $path = Write-HarnessApprovalRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -Record $record

    return [ordered]@{
        approval_id = $ApprovalIdentifier
        status = $record.status
        path = $path
        has_approval = ($record.status -eq "APPROVED")
    }
}

function Get-HarnessApprovalStatus {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId,
        [Parameter(Mandatory = $true)][string]$ApprovalIdentifier
    )

    $record = Read-HarnessApprovalRecord -RootPath $RootPath -RunIdentifier $RunIdentifier -ApprovalIdentifier $ApprovalIdentifier
    $toolCheck = Test-HarnessToolCall -Name $record.tool -AgentName $record.agent -HasApproval ($record.status -eq "APPROVED")

    return [ordered]@{
        approval_id = $record.approval_id
        run_id = $record.run_id
        task_id = $record.task_id
        tool = $record.tool
        agent = $record.agent
        risk_level = $record.risk_level
        status = $record.status
        has_approval = ($record.status -eq "APPROVED")
        tool_allowed = $toolCheck.allowed
        tool_reason = $toolCheck.reason
    }
}

function Invoke-HarnessApprovalFlowSelfTest {
    param([string]$RootPath = $rootPath)

    $selfTestRunId = "approval-flow-self-test"
    $request = New-HarnessApprovalRequest -RootPath $RootPath -RunIdentifier $selfTestRunId -TaskIdentifier "TASK-APPROVAL-FLOW-SELF-TEST" -Tool "shell_write" -AgentName "OwnerAgent" -Risk "high"
    $requestedStatus = Get-HarnessApprovalStatus -RootPath $RootPath -RunIdentifier $selfTestRunId -ApprovalIdentifier $request.approval_id
    if ($requestedStatus.tool_allowed -or $requestedStatus.tool_reason -ne "approval_required") {
        throw "Expected requested high-risk approval to keep tool blocked."
    }

    Set-HarnessApprovalDecision -RootPath $RootPath -RunIdentifier $selfTestRunId -ApprovalIdentifier $request.approval_id -Decision "APPROVED" -ApproverName "local-self-test" | Out-Null
    $approvedStatus = Get-HarnessApprovalStatus -RootPath $RootPath -RunIdentifier $selfTestRunId -ApprovalIdentifier $request.approval_id
    if (-not $approvedStatus.tool_allowed -or $approvedStatus.tool_reason -ne "allowed") {
        throw "Expected approved high-risk approval to allow tool."
    }

    $rejectedRequest = New-HarnessApprovalRequest -RootPath $RootPath -RunIdentifier $selfTestRunId -TaskIdentifier "TASK-APPROVAL-FLOW-SELF-TEST" -ApprovalIdentifier "approval-rejected-self-test" -Tool "shell_write" -AgentName "OwnerAgent" -Risk "high"
    Set-HarnessApprovalDecision -RootPath $RootPath -RunIdentifier $selfTestRunId -ApprovalIdentifier $rejectedRequest.approval_id -Decision "REJECTED" -ApproverName "local-self-test" | Out-Null
    $rejectedStatus = Get-HarnessApprovalStatus -RootPath $RootPath -RunIdentifier $selfTestRunId -ApprovalIdentifier $rejectedRequest.approval_id
    if ($rejectedStatus.tool_allowed -or $rejectedStatus.tool_reason -ne "approval_required") {
        throw "Expected rejected approval to keep high-risk tool blocked."
    }

    Write-Host "Approval flow self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($approvalFlowCommand) {
        "SelfTest" {
            Invoke-HarnessApprovalFlowSelfTest -RootPath $rootPath
        }
        "Request" {
            New-HarnessApprovalRequest -RootPath $rootPath -RunIdentifier $RunId -TaskIdentifier $TaskId -ApprovalIdentifier $ApprovalId -Tool $ToolName -AgentName $Agent -Risk $RiskLevel -RequestReason $Reason | ConvertTo-Json -Depth 8
        }
        "Approve" {
            if (-not $ApprovalId) { throw "Approve requires -ApprovalId." }
            Set-HarnessApprovalDecision -RootPath $rootPath -RunIdentifier $RunId -ApprovalIdentifier $ApprovalId -Decision "APPROVED" -ApproverName $Approver | ConvertTo-Json -Depth 8
        }
        "Reject" {
            if (-not $ApprovalId) { throw "Reject requires -ApprovalId." }
            Set-HarnessApprovalDecision -RootPath $rootPath -RunIdentifier $RunId -ApprovalIdentifier $ApprovalId -Decision "REJECTED" -ApproverName $Approver | ConvertTo-Json -Depth 8
        }
        "Status" {
            if (-not $ApprovalId) { throw "Status requires -ApprovalId." }
            Get-HarnessApprovalStatus -RootPath $rootPath -RunIdentifier $RunId -ApprovalIdentifier $ApprovalId | ConvertTo-Json -Depth 8
        }
    }
}
