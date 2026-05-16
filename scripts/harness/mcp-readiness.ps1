param(
    [ValidateSet("SelfTest", "Check")]
    [string]$Command = "SelfTest",

    [string]$Root = "."
)

$ErrorActionPreference = "Stop"

$mcpReadinessCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/mcp-config.ps1")

function Test-CommandResolvable {
    param([Parameter(Mandatory = $true)][string]$CommandName)

    $resolved = Get-Command -Name $CommandName -ErrorAction SilentlyContinue
    return $null -ne $resolved
}

function Invoke-HarnessMcpReadinessCheck {
    param([string]$RootPath = ".")

    $config = Get-HarnessMcpConfiguration -RootPath $RootPath
    $servers = @()

    foreach ($name in $config.servers.Keys) {
        $server = $config.servers[$name]
        $commandResolvable = Test-CommandResolvable -CommandName $server.command
        $requiresPackageDownload = ($server.command -match '^npx(\.cmd)?$' -and ($server.args -contains "-y"))

        $blockedReasons = @()
        if (-not $commandResolvable) {
            $blockedReasons += "command_not_resolvable"
        }
        if ($requiresPackageDownload) {
            $blockedReasons += "package_download_requires_network_or_approval"
        }

        $servers += [ordered]@{
            name = $name
            command = $server.command
            args = $server.args
            risk_level = $server.risk_level
            exposed_tool_count = $server.exposed_tools.Count
            command_resolvable = $commandResolvable
            real_start_blocked = ($blockedReasons.Count -gt 0)
            blocked_reasons = $blockedReasons
        }
    }

    return [ordered]@{
        ready_for_config_use = ($servers.Count -gt 0 -and @($servers | Where-Object { $_.exposed_tool_count -eq 0 }).Count -eq 0)
        real_start_verified = $false
        real_start_requires_approval = $true
        servers = $servers
    }
}

function Invoke-McpReadinessSelfTest {
    param([string]$RootPath = ".")

    $result = Invoke-HarnessMcpReadinessCheck -RootPath $RootPath
    if (-not $result.ready_for_config_use) {
        throw "Expected MCP config to be ready for config-level use."
    }
    if ($result.real_start_verified) {
        throw "Readiness check must not claim real MCP startup verification."
    }
    if ($result.servers.Count -lt 2) {
        throw "Expected at least two configured MCP servers."
    }

    Write-Host "MCP readiness self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($mcpReadinessCommand) {
        "SelfTest" {
            Invoke-McpReadinessSelfTest -RootPath $rootPath
        }
        "Check" {
            Invoke-HarnessMcpReadinessCheck -RootPath $rootPath | ConvertTo-Json -Depth 8
        }
    }
}

