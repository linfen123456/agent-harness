param(
    [ValidateSet("SelfTest", "Validate")]
    [string]$Command = "SelfTest",

    [string]$ToolName,
    [string]$Agent = "CoderAgent",
    [string]$Path,
    [switch]$Approved
)

$ErrorActionPreference = "Stop"

$Script:HarnessTools = @{
    file_read            = @{
        risk_level     = "low"
        allowed_agents = @("OwnerAgent", "PlannerAgent", "CoderAgent", "ReviewerAgent", "QAAgent")
        denied_paths   = @(".env", "*.pem", "*secret*", "*token*")
        requires_human_approval = $false
    }
    file_write           = @{
        risk_level     = "medium"
        allowed_agents = @("CoderAgent", "OwnerAgent")
        denied_paths   = @(".env", "*.pem", "*secret*", "*token*")
        requires_human_approval = $false
    }
    shell_read           = @{
        risk_level     = "medium"
        allowed_agents = @("OwnerAgent", "PlannerAgent", "CoderAgent", "ReviewerAgent", "QAAgent")
        denied_paths   = @()
        requires_human_approval = $false
    }
    shell_write          = @{
        risk_level     = "high"
        allowed_agents = @("OwnerAgent")
        denied_paths   = @()
        requires_human_approval = $true
    }
    mcp_browser_snapshot = @{
        risk_level     = "medium"
        allowed_agents = @("OwnerAgent", "PlannerAgent", "CoderAgent", "ReviewerAgent", "QAAgent")
        denied_paths   = @()
        requires_human_approval = $false
    }
}

function Test-HarnessPathDenied {
    param(
        [string]$CandidatePath,
        [string[]]$DeniedPatterns
    )

    if (-not $CandidatePath) {
        return $false
    }

    $normalized = $CandidatePath.Replace("\", "/")
    foreach ($pattern in $DeniedPatterns) {
        if ($normalized -like $pattern -or (Split-Path -Leaf $normalized) -like $pattern) {
            return $true
        }
    }

    return $false
}

function Test-HarnessToolCall {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$AgentName,
        [string]$TargetPath,
        [bool]$HasApproval = $false
    )

    $result = [ordered]@{
        allowed = $false
        tool    = $Name
        agent   = $AgentName
        reason  = ""
        risk_level = $null
    }

    if (-not $Script:HarnessTools.ContainsKey($Name)) {
        $result.reason = "tool_not_registered"
        return $result
    }

    $tool = $Script:HarnessTools[$Name]
    $result.risk_level = $tool.risk_level

    if ($tool.allowed_agents -notcontains $AgentName) {
        $result.reason = "agent_not_allowed"
        return $result
    }

    if (Test-HarnessPathDenied -CandidatePath $TargetPath -DeniedPatterns $tool.denied_paths) {
        $result.reason = "path_denied"
        return $result
    }

    if ($tool.requires_human_approval -and -not $HasApproval) {
        $result.reason = "approval_required"
        return $result
    }

    $result.allowed = $true
    $result.reason = "allowed"
    return $result
}

function Get-HarnessToolDefinitions {
    return $Script:HarnessTools
}

function Invoke-ToolRegistrySelfTest {
    $allowed = Test-HarnessToolCall -Name "file_read" -AgentName "ReviewerAgent" -TargetPath "docs/README.md"
    if (-not $allowed.allowed) {
        throw "Expected ReviewerAgent file_read to be allowed."
    }

    $missing = Test-HarnessToolCall -Name "unknown_tool" -AgentName "CoderAgent"
    if ($missing.allowed -or $missing.reason -ne "tool_not_registered") {
        throw "Expected unknown tool to be rejected."
    }

    $reviewerWrite = Test-HarnessToolCall -Name "file_write" -AgentName "ReviewerAgent" -TargetPath "docs/README.md"
    if ($reviewerWrite.allowed -or $reviewerWrite.reason -ne "agent_not_allowed") {
        throw "Expected ReviewerAgent file_write to be rejected."
    }

    $secret = Test-HarnessToolCall -Name "file_read" -AgentName "CoderAgent" -TargetPath ".env"
    if ($secret.allowed -or $secret.reason -ne "path_denied") {
        throw "Expected sensitive path to be rejected."
    }

    $highRisk = Test-HarnessToolCall -Name "shell_write" -AgentName "OwnerAgent"
    if ($highRisk.allowed -or $highRisk.reason -ne "approval_required") {
        throw "Expected high-risk tool without approval to be rejected."
    }

    Write-Host "Tool registry self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($Command) {
        "SelfTest" {
            Invoke-ToolRegistrySelfTest
        }
        "Validate" {
            if (-not $ToolName) {
                throw "Validate requires -ToolName."
            }
            $result = Test-HarnessToolCall -Name $ToolName -AgentName $Agent -TargetPath $Path -HasApproval $Approved.IsPresent
            $result | ConvertTo-Json -Depth 6
            if (-not $result.allowed) {
                exit 1
            }
        }
    }
}

