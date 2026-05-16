param(
    [ValidateSet("SelfTest", "Estimate", "Route")]
    [string]$Command = "SelfTest",

    [int]$InputTokens = 0,
    [int]$OutputTokens = 0,
    [int]$ToolResultTokens = 0,
    [int]$DurationMs = 0,
    [int]$BudgetMicros = 0,
    [ValidateSet("low", "medium", "high")]
    [string]$RiskLevel = "low",
    [string]$Model = ""
)

$ErrorActionPreference = "Stop"

$Script:ModelPolicies = @{
    low = @{
        model = "efficient-coding"
        fallback = "medium-coding"
        max_tokens = 16000
        input_token_micros = 1
        output_token_micros = 4
        tool_token_micros = 1
    }
    medium = @{
        model = "strong-coding"
        fallback = "medium-coding"
        max_tokens = 32000
        input_token_micros = 2
        output_token_micros = 8
        tool_token_micros = 1
    }
    high = @{
        model = "frontier-review"
        fallback = "strong-coding"
        max_tokens = 64000
        input_token_micros = 4
        output_token_micros = 12
        tool_token_micros = 2
    }
}

function Get-HarnessModelRoute {
    param([ValidateSet("low", "medium", "high")][string]$Risk)

    $policy = $Script:ModelPolicies[$Risk]
    return [ordered]@{
        risk_level = $Risk
        model = $policy.model
        fallback = $policy.fallback
        max_tokens = $policy.max_tokens
    }
}

function Measure-HarnessCost {
    param(
        [Parameter(Mandatory = $true)][ValidateSet("low", "medium", "high")][string]$Risk,
        [int]$InputTokenCount,
        [int]$OutputTokenCount,
        [int]$ToolResultTokenCount,
        [int]$ElapsedMs,
        [int]$BudgetMicroUnits = 0,
        [string]$RequestedModel = ""
    )

    foreach ($value in @($InputTokenCount, $OutputTokenCount, $ToolResultTokenCount, $ElapsedMs, $BudgetMicroUnits)) {
        if ($value -lt 0) {
            throw "Token, duration and budget values must be non-negative integers."
        }
    }

    $policy = $Script:ModelPolicies[$Risk]
    $selectedModel = if ($RequestedModel) { $RequestedModel } else { $policy.model }
    $modelCost = ($InputTokenCount * $policy.input_token_micros) + ($OutputTokenCount * $policy.output_token_micros)
    $toolCost = $ToolResultTokenCount * $policy.tool_token_micros
    $totalCost = $modelCost + $toolCost
    $totalTokens = $InputTokenCount + $OutputTokenCount + $ToolResultTokenCount
    $budgetExceeded = ($BudgetMicroUnits -gt 0 -and $totalCost -gt $BudgetMicroUnits)

    return [ordered]@{
        model = $selectedModel
        risk_level = $Risk
        input_tokens = $InputTokenCount
        output_tokens = $OutputTokenCount
        tool_result_tokens = $ToolResultTokenCount
        total_tokens = $totalTokens
        duration_ms = $ElapsedMs
        model_cost_micros = $modelCost
        tool_cost_micros = $toolCost
        total_cost_micros = $totalCost
        budget_micros = $BudgetMicroUnits
        budget_exceeded = $budgetExceeded
        decision = if ($budgetExceeded) { "FUSE" } else { "ALLOW" }
    }
}

function Invoke-CostBudgetSelfTest {
    $lowRoute = Get-HarnessModelRoute -Risk "low"
    if ($lowRoute.model -ne "efficient-coding") {
        throw "Expected low risk route to use efficient-coding."
    }

    $highRoute = Get-HarnessModelRoute -Risk "high"
    if ($highRoute.model -ne "frontier-review") {
        throw "Expected high risk route to use frontier-review."
    }

    $allowed = Measure-HarnessCost -Risk "medium" -InputTokenCount 1000 -OutputTokenCount 500 -ToolResultTokenCount 250 -ElapsedMs 1200 -BudgetMicroUnits 10000
    if ($allowed.total_tokens -ne 1750) {
        throw "Expected total token count to include input, output and tool result tokens."
    }
    if ($allowed.total_cost_micros -ne 6250) {
        throw "Expected medium cost to be 6250 micros."
    }
    if ($allowed.decision -ne "ALLOW") {
        throw "Expected cost within budget to be allowed."
    }

    $fused = Measure-HarnessCost -Risk "medium" -InputTokenCount 1000 -OutputTokenCount 500 -ToolResultTokenCount 250 -ElapsedMs 1200 -BudgetMicroUnits 6000
    if ($fused.decision -ne "FUSE" -or -not $fused.budget_exceeded) {
        throw "Expected over-budget task to trigger fuse."
    }

    $negativeRejected = $false
    try {
        Measure-HarnessCost -Risk "low" -InputTokenCount -1 | Out-Null
    } catch {
        $negativeRejected = $true
    }
    if (-not $negativeRejected) {
        throw "Expected negative token values to be rejected."
    }

    Write-Host "Cost budget self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($Command) {
        "SelfTest" {
            Invoke-CostBudgetSelfTest
        }
        "Estimate" {
            Measure-HarnessCost -Risk $RiskLevel -InputTokenCount $InputTokens -OutputTokenCount $OutputTokens -ToolResultTokenCount $ToolResultTokens -ElapsedMs $DurationMs -BudgetMicroUnits $BudgetMicros -RequestedModel $Model | ConvertTo-Json -Depth 8
        }
        "Route" {
            Get-HarnessModelRoute -Risk $RiskLevel | ConvertTo-Json -Depth 6
        }
    }
}

