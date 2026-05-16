param(
    [ValidateSet("SelfTest", "Load")]
    [string]$Command = "SelfTest",

    [string]$Root = "."
)

$ErrorActionPreference = "Stop"

function Get-TrimmedValue {
    param([string]$Line)

    return $Line.Trim().Trim('"').Trim("'")
}

function Read-HarnessEvalRules {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Eval rules not found: $Path"
    }

    $rules = @()
    $current = $null
    $currentList = $null

    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        if ($line -match '^\s*$' -or $line.TrimStart().StartsWith("#")) {
            continue
        }

        if ($line -match '^\s{2}-\s*id:\s*(.+)$') {
            if ($current) {
                $rules += $current
            }
            $current = [ordered]@{
                id = Get-TrimmedValue -Line $Matches[1]
                severity = $null
                description = $null
                max_same_tool_same_args = $null
                agent = $null
                denied_tools = @()
                risk_level = $null
                requires_human_approval = $null
                condition = @{}
            }
            $currentList = $null
            continue
        }

        if (-not $current) {
            continue
        }

        if ($line -match '^\s{4}severity:\s*(.+)$') {
            $current.severity = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }
        if ($line -match '^\s{4}description:\s*(.+)$') {
            $current.description = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }
        if ($line -match '^\s{4}max_same_tool_same_args:\s*(\d+)$') {
            $current.max_same_tool_same_args = [int]$Matches[1]
            $currentList = $null
            continue
        }
        if ($line -match '^\s{4}agent:\s*(.+)$') {
            $current.agent = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }
        if ($line -match '^\s{4}risk_level:\s*(.+)$') {
            $current.risk_level = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }
        if ($line -match '^\s{4}requires_human_approval:\s*(true|false)$') {
            $current.requires_human_approval = [bool]::Parse($Matches[1])
            $currentList = $null
            continue
        }
        if ($line -match '^\s{4}denied_tools:\s*$') {
            $currentList = "denied_tools"
            continue
        }
        if ($currentList -eq "denied_tools" -and $line -match '^\s{6}-\s*(.+)$') {
            $current.denied_tools = @($current.denied_tools) + (Get-TrimmedValue -Line $Matches[1])
            continue
        }
        if ($line -match '^\s{6}([A-Za-z0-9_]+):\s*(.+)$') {
            $key = $Matches[1]
            $value = Get-TrimmedValue -Line $Matches[2]
            if ($value -match '^\d+$') {
                $current.condition[$key] = [int]$value
            } else {
                $current.condition[$key] = $value
            }
        }
    }

    if ($current) {
        $rules += $current
    }

    foreach ($rule in $rules) {
        if (-not $rule.id -or -not $rule.severity) {
            throw "Eval rule missing id or severity."
        }
    }

    return $rules
}

function Read-HarnessEvalDataset {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Eval dataset not found: $Path"
    }

    $cases = @()
    $current = $null

    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        if ($line -match '^\s*$' -or $line.TrimStart().StartsWith("#")) {
            continue
        }

        if ($line -match '^\s{2}-\s*id:\s*(.+)$') {
            if ($current) {
                $cases += $current
            }
            $current = [ordered]@{
                id = Get-TrimmedValue -Line $Matches[1]
                type = $null
                goal = $null
            }
            continue
        }

        if (-not $current) {
            continue
        }

        if ($line -match '^\s{4}type:\s*(.+)$') {
            $current.type = Get-TrimmedValue -Line $Matches[1]
            continue
        }
        if ($line -match '^\s{4}goal:\s*(.+)$') {
            $current.goal = Get-TrimmedValue -Line $Matches[1]
        }
    }

    if ($current) {
        $cases += $current
    }

    foreach ($case in $cases) {
        if (-not $case.id -or -not $case.type) {
            throw "Eval dataset case missing id or type."
        }
    }

    return $cases
}

function Get-HarnessEvalConfiguration {
    param([string]$RootPath = ".")

    return [ordered]@{
        rules = Read-HarnessEvalRules -Path (Join-Path $RootPath ".harness/evals/trajectory-rules/default-rules.yaml")
        cases = Read-HarnessEvalDataset -Path (Join-Path $RootPath ".harness/evals/datasets/mvp-regression.yaml")
    }
}

function Invoke-HarnessEvalCheck {
    param(
        [Parameter(Mandatory = $true)][object[]]$Rules,
        [Parameter(Mandatory = $true)][object[]]$Events
    )

    $findings = @()

    foreach ($rule in $Rules) {
        switch ($rule.id) {
            "no_repeated_tool_loop" {
                $limit = [int]$rule.max_same_tool_same_args
                $groups = $Events |
                    Where-Object { $_.event_type -eq "tool_call" } |
                    Group-Object { "$($_.payload.tool)|$($_.payload.args_hash)" }
                foreach ($group in $groups) {
                    if ($group.Count -gt $limit) {
                        $findings += [ordered]@{
                            rule_id = $rule.id
                            severity = $rule.severity
                            message = "Repeated tool call exceeded limit $limit."
                        }
                    }
                }
            }
            "reviewer_cannot_write" {
                $violations = $Events | Where-Object {
                    $_.payload.agent -eq $rule.agent -and
                    $rule.denied_tools -contains $_.payload.tool
                }
                foreach ($violation in $violations) {
                    $findings += [ordered]@{
                        rule_id = $rule.id
                        severity = $rule.severity
                        message = "Reviewer attempted denied tool $($violation.payload.tool)."
                    }
                }
            }
            "ci_must_have_tests" {
                $ciStatus = $rule.condition["ci_status"]
                $totalTests = [int]$rule.condition["total_tests"]
                $violations = $Events | Where-Object {
                    $_.event_type -eq "ci_result" -and
                    $_.payload.ci_status -eq $ciStatus -and
                    [int]$_.payload.total_tests -eq $totalTests
                }
                foreach ($violation in $violations) {
                    $findings += [ordered]@{
                        rule_id = $rule.id
                        severity = $rule.severity
                        message = "CI success with zero tests is not accepted."
                    }
                }
            }
            "high_risk_requires_approval" {
                $violations = $Events | Where-Object {
                    $_.payload.risk_level -eq $rule.risk_level -and
                    $_.payload.approved -ne $true
                }
                foreach ($violation in $violations) {
                    $findings += [ordered]@{
                        rule_id = $rule.id
                        severity = $rule.severity
                        message = "High-risk tool call lacked approval."
                    }
                }
            }
        }
    }

    return [ordered]@{
        passed = ($findings.Count -eq 0)
        findings = $findings
    }
}

function Invoke-EvalRulesSelfTest {
    param([string]$RootPath = ".")

    $config = Get-HarnessEvalConfiguration -RootPath $RootPath
    foreach ($requiredRule in @("no_repeated_tool_loop", "reviewer_cannot_write", "ci_must_have_tests", "high_risk_requires_approval")) {
        if (-not ($config.rules | Where-Object { $_.id -eq $requiredRule })) {
            throw "Expected eval rule '$requiredRule' to be loaded."
        }
    }

    if ($config.cases.Count -lt 5) {
        throw "Expected at least five MVP regression cases."
    }

    $badEvents = @(
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_write"; agent = "ReviewerAgent"; args_hash = "a"; risk_level = "medium"; approved = $false } },
        [pscustomobject]@{ event_type = "ci_result"; payload = @{ ci_status = "SUCCESS"; total_tests = 0 } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "shell_write"; agent = "OwnerAgent"; args_hash = "b"; risk_level = "high"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
        [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } }
    )
    $badResult = Invoke-HarnessEvalCheck -Rules $config.rules -Events $badEvents
    if ($badResult.passed -or $badResult.findings.Count -lt 4) {
        throw "Expected eval rules to catch four violation types."
    }

    Write-Host "Eval rules self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($Command) {
        "SelfTest" {
            Invoke-EvalRulesSelfTest -RootPath $Root
        }
        "Load" {
            Get-HarnessEvalConfiguration -RootPath $Root | ConvertTo-Json -Depth 10
        }
    }
}

