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

function Read-HarnessMcpRegistry {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "MCP registry not found: $Path"
    }

    $servers = [ordered]@{}
    $currentServer = $null
    $currentList = $null

    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        if ($line -match '^\s*$' -or $line.TrimStart().StartsWith("#")) {
            continue
        }

        if ($line -match '^  ([A-Za-z0-9_-]+):\s*$') {
            $currentServer = $Matches[1]
            $servers[$currentServer] = [ordered]@{
                command = $null
                args = @()
                risk_level = $null
                exposed_tools = @()
            }
            $currentList = $null
            continue
        }

        if (-not $currentServer) {
            continue
        }

        if ($line -match '^\s{4}command:\s*(.+)$') {
            $servers[$currentServer].command = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }

        if ($line -match '^\s{4}risk_level:\s*(.+)$') {
            $servers[$currentServer].risk_level = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }

        if ($line -match '^\s{4}(args|exposed_tools):\s*$') {
            $currentList = $Matches[1]
            continue
        }

        if ($currentList -and $line -match '^\s{6}-\s*(.+)$') {
            $value = Get-TrimmedValue -Line $Matches[1]
            $servers[$currentServer][$currentList] = @($servers[$currentServer][$currentList]) + $value
            continue
        }
    }

    foreach ($name in $servers.Keys) {
        $server = $servers[$name]
        if (-not $server.command) {
            throw "MCP server '$name' is missing command."
        }
        if (-not $server.risk_level) {
            throw "MCP server '$name' is missing risk_level."
        }
        if (-not $server.exposed_tools -or $server.exposed_tools.Count -eq 0) {
            throw "MCP server '$name' must expose at least one whitelisted tool."
        }
    }

    return $servers
}

function Read-HarnessMcpPolicies {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "MCP policies not found: $Path"
    }

    $policies = @()
    $current = $null
    $currentList = $null

    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        if ($line -match '^\s*$' -or $line.TrimStart().StartsWith("#")) {
            continue
        }

        if ($line -match '^\s{2}-\s*id:\s*(.+)$') {
            if ($current) {
                $policies += $current
            }
            $current = [ordered]@{
                id = Get-TrimmedValue -Line $Matches[1]
                action = $null
                blocked_paths = @()
                applies_to = @()
                risk_level = $null
            }
            $currentList = $null
            continue
        }

        if (-not $current) {
            continue
        }

        if ($line -match '^\s{4}action:\s*(.+)$') {
            $current.action = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }

        if ($line -match '^\s{4}risk_level:\s*(.+)$') {
            $current.risk_level = Get-TrimmedValue -Line $Matches[1]
            $currentList = $null
            continue
        }

        if ($line -match '^\s{4}(blocked_paths|applies_to):\s*$') {
            $currentList = $Matches[1]
            continue
        }

        if ($currentList -and $line -match '^\s{6}-\s*(.+)$') {
            $value = Get-TrimmedValue -Line $Matches[1]
            $current[$currentList] = @($current[$currentList]) + $value
        }
    }

    if ($current) {
        $policies += $current
    }

    foreach ($policy in $policies) {
        if (-not $policy.id -or -not $policy.action) {
            throw "MCP policy missing id or action."
        }
    }

    return $policies
}

function Get-HarnessMcpConfiguration {
    param([string]$RootPath = ".")

    $registryPath = Join-Path $RootPath ".harness/mcp/registry.yaml"
    $policiesPath = Join-Path $RootPath ".harness/mcp/policies.yaml"

    return [ordered]@{
        servers = Read-HarnessMcpRegistry -Path $registryPath
        policies = Read-HarnessMcpPolicies -Path $policiesPath
    }
}

function Invoke-McpConfigSelfTest {
    param([string]$RootPath = ".")

    $config = Get-HarnessMcpConfiguration -RootPath $RootPath

    foreach ($required in @("chrome-devtools", "playwright")) {
        if (-not $config.servers.Contains($required)) {
            throw "Expected MCP server '$required' to be loaded."
        }
        if ($config.servers[$required].exposed_tools.Count -eq 0) {
            throw "Expected MCP server '$required' to expose whitelisted tools."
        }
    }

    $browserPolicy = $config.policies | Where-Object { $_.id -eq "browser_content_untrusted" }
    if (-not $browserPolicy -or $browserPolicy.action -ne "label_untrusted") {
        throw "Expected browser content policy to label data as untrusted."
    }

    $blockedPolicy = $config.policies | Where-Object { $_.id -eq "block_sensitive_file_access" }
    if (-not $blockedPolicy -or $blockedPolicy.blocked_paths.Count -eq 0) {
        throw "Expected sensitive file access policy to define blocked paths."
    }

    Write-Host "MCP config self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($Command) {
        "SelfTest" {
            Invoke-McpConfigSelfTest -RootPath $Root
        }
        "Load" {
            Get-HarnessMcpConfiguration -RootPath $Root | ConvertTo-Json -Depth 8
        }
    }
}

