param(
    [ValidateSet("SelfTest", "Validate")]
    [string]$Command = "SelfTest",

    [string]$Root = "."
)

$ErrorActionPreference = "Stop"

function Assert-SupportedYamlLine {
    param(
        [string]$RelativePath,
        [string]$Line,
        [int]$LineNumber,
        [string[]]$Patterns
    )

    if ($Line -match '^\s*$' -or $Line.TrimStart().StartsWith("#")) {
        return
    }

    foreach ($pattern in $Patterns) {
        if ($Line -match $pattern) {
            return
        }
    }

    throw "Unsupported YAML shape in $RelativePath at line ${LineNumber}: $Line"
}

function Test-HarnessYamlSchema {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$RelativePath,
        [Parameter(Mandatory = $true)][ValidateSet("McpRegistry", "McpPolicies", "EvalRules", "EvalDataset")][string]$Schema
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Missing YAML file: $RelativePath"
    }

    $patternsBySchema = @{
        McpRegistry = @(
            '^servers:\s*$',
            '^\s{2}[A-Za-z0-9_-]+:\s*$',
            '^\s{4}(command|risk_level):\s*.+$',
            '^\s{4}(args|exposed_tools):\s*$',
            '^\s{6}-\s*.+$'
        )
        McpPolicies = @(
            '^policies:\s*$',
            '^\s{2}-\s*id:\s*.+$',
            '^\s{4}(description|action|risk_level):\s*.+$',
            '^\s{4}(applies_to|blocked_paths):\s*$',
            '^\s{6}-\s*.+$'
        )
        EvalRules = @(
            '^rules:\s*$',
            '^\s{2}-\s*id:\s*.+$',
            '^\s{4}(severity|description|agent|risk_level):\s*.+$',
            '^\s{4}(max_same_tool_same_args):\s*\d+\s*$',
            '^\s{4}(requires_human_approval):\s*(true|false)\s*$',
            '^\s{4}(denied_tools|condition):\s*$',
            '^\s{6}-\s*.+$',
            '^\s{6}[A-Za-z0-9_]+:\s*.+$'
        )
        EvalDataset = @(
            '^cases:\s*$',
            '^\s{2}-\s*id:\s*.+$',
            '^\s{4}(type|goal):\s*.+$'
        )
    }

    $patterns = $patternsBySchema[$Schema]
    $lines = Get-Content -LiteralPath $Path -Encoding UTF8
    for ($i = 0; $i -lt $lines.Count; $i++) {
        Assert-SupportedYamlLine -RelativePath $RelativePath -Line $lines[$i] -LineNumber ($i + 1) -Patterns $patterns
    }

    $content = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    switch ($Schema) {
        "McpRegistry" {
            foreach ($required in @("servers:", "command:", "risk_level:", "exposed_tools:")) {
                if ($content -notmatch [regex]::Escape($required)) {
                    throw "$RelativePath is missing required marker: $required"
                }
            }
        }
        "McpPolicies" {
            foreach ($required in @("policies:", "id:", "action:")) {
                if ($content -notmatch [regex]::Escape($required)) {
                    throw "$RelativePath is missing required marker: $required"
                }
            }
        }
        "EvalRules" {
            foreach ($required in @("rules:", "id:", "severity:")) {
                if ($content -notmatch [regex]::Escape($required)) {
                    throw "$RelativePath is missing required marker: $required"
                }
            }
        }
        "EvalDataset" {
            foreach ($required in @("cases:", "id:", "type:")) {
                if ($content -notmatch [regex]::Escape($required)) {
                    throw "$RelativePath is missing required marker: $required"
                }
            }
        }
    }

    return [ordered]@{
        file = $RelativePath
        schema = $Schema
        valid = $true
        lines_checked = $lines.Count
    }
}

function Invoke-HarnessConfigSchemaCheck {
    param([string]$RootPath = ".")

    $checks = @(
        @{ Path = ".harness/mcp/registry.yaml"; Schema = "McpRegistry" },
        @{ Path = ".harness/mcp/policies.yaml"; Schema = "McpPolicies" },
        @{ Path = ".harness/evals/trajectory-rules/default-rules.yaml"; Schema = "EvalRules" },
        @{ Path = ".harness/evals/datasets/mvp-regression.yaml"; Schema = "EvalDataset" }
    )

    $results = @()
    foreach ($check in $checks) {
        $fullPath = Join-Path $RootPath $check.Path
        $results += Test-HarnessYamlSchema -Path $fullPath -RelativePath $check.Path -Schema $check.Schema
    }

    return [ordered]@{
        valid = $true
        checked_files = $results.Count
        results = $results
    }
}

function Invoke-ConfigSchemaSelfTest {
    param([string]$RootPath = ".")

    $result = Invoke-HarnessConfigSchemaCheck -RootPath $RootPath
    if (-not $result.valid -or $result.checked_files -ne 4) {
        throw "Expected four Harness YAML files to pass schema checks."
    }

    $rejected = $false
    try {
        Assert-SupportedYamlLine -RelativePath "inline-test.yaml" -Line "    unsupported_nested:" -LineNumber 1 -Patterns @('^known:\s*$')
    } catch {
        $rejected = $true
    }
    if (-not $rejected) {
        throw "Expected unsupported YAML line to be rejected."
    }

    Write-Host "Config schema self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($Command) {
        "SelfTest" {
            Invoke-ConfigSchemaSelfTest -RootPath $Root
        }
        "Validate" {
            Invoke-HarnessConfigSchemaCheck -RootPath $Root | ConvertTo-Json -Depth 8
        }
    }
}

