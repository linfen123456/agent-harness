param(
    [ValidateSet("SelfTest", "Export")]
    [string]$Command = "SelfTest",

    [string]$Root = ".",
    [string]$RunId = ("template-export-" + (Get-Date -Format "yyyyMMddHHmmss"))
)

$ErrorActionPreference = "Stop"

$templateExportCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path

function Get-HarnessTemplateFiles {
    param([string]$RootPath = $rootPath)

    $harnessRoot = Join-Path $RootPath ".harness"
    if (-not (Test-Path -LiteralPath $harnessRoot)) {
        throw "Missing .harness template directory."
    }

    $excludedPrefixes = @(
        ".harness/changes/",
        ".harness/runs/"
    )

    $files = @()
    foreach ($file in Get-ChildItem -LiteralPath $harnessRoot -Recurse -File) {
        $relative = $file.FullName.Substring($RootPath.Length + 1).Replace("\", "/")
        $excluded = $false
        foreach ($prefix in $excludedPrefixes) {
            if ($relative.StartsWith($prefix)) {
                $excluded = $true
                break
            }
        }
        if ($excluded) {
            continue
        }

        $category = if ($relative.StartsWith(".harness/agents/")) {
            "agents"
        } elseif ($relative.StartsWith(".harness/rules/")) {
            "rules"
        } elseif ($relative.StartsWith(".harness/skills/")) {
            "skills"
        } elseif ($relative.StartsWith(".harness/mcp/")) {
            "mcp"
        } elseif ($relative.StartsWith(".harness/evals/")) {
            "evals"
        } else {
            "other"
        }

        $files += [pscustomobject][ordered]@{
            path = $relative
            category = $category
            bytes = $file.Length
        }
    }

    return @($files | Sort-Object path)
}

function New-HarnessTemplateCopyPlan {
    param(
        [Parameter(Mandatory = $true)][object[]]$Files,
        [Parameter(Mandatory = $true)][string]$RunIdentifier
    )

    $lines = @(
        "# Harness Template Copy Plan",
        "",
        "Run ID: $RunIdentifier",
        "",
        "## Scope",
        "",
        "- Source: current repository .harness/ template files.",
        "- Target: not selected.",
        "- External project writes: require separate user authorization.",
        "- Excluded: .harness/runs/ and .harness/changes/.",
        "",
        "## Files",
        ""
    )

    foreach ($file in $Files) {
        $lines += "- $($file.path) -> <target>/$($file.path)"
    }

    return ($lines -join [Environment]::NewLine)
}

function Invoke-HarnessTemplateExport {
    param(
        [string]$RootPath = $rootPath,
        [string]$RunIdentifier = $RunId
    )

    $files = @(Get-HarnessTemplateFiles -RootPath $RootPath)
    $categories = @($files | Group-Object category | ForEach-Object {
        [pscustomobject][ordered]@{
            category = $_.Name
            count = $_.Count
        }
    } | Sort-Object category)

    $outputDir = Join-Path $RootPath ".harness/runs/$RunIdentifier/template-export"
    if (-not (Test-Path -LiteralPath $outputDir)) {
        New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
    }

    $manifest = [ordered]@{
        run_id = $RunIdentifier
        generated_at = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        source = ".harness"
        target_selected = $false
        external_write_requires_authorization = $true
        excluded = @(".harness/runs/", ".harness/changes/")
        file_count = $files.Count
        categories = $categories
        files = $files
    }

    $manifestPath = Join-Path $outputDir "manifest.json"
    $copyPlanPath = Join-Path $outputDir "copy-plan.md"
    $manifest | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $manifestPath -Encoding UTF8
    New-HarnessTemplateCopyPlan -Files $files -RunIdentifier $RunIdentifier | Set-Content -LiteralPath $copyPlanPath -Encoding UTF8

    return [ordered]@{
        verdict = "PASS"
        run_id = $RunIdentifier
        manifest_path = $manifestPath
        copy_plan_path = $copyPlanPath
        file_count = $files.Count
        categories = $categories
        external_write_requires_authorization = $true
    }
}

function Invoke-HarnessTemplateExportSelfTest {
    param([string]$RootPath = $rootPath)

    $result = Invoke-HarnessTemplateExport -RootPath $RootPath -RunIdentifier "template-export-self-test"
    $categoryNames = @($result.categories | ForEach-Object { $_.category })
    foreach ($required in @("agents", "rules", "skills", "mcp", "evals")) {
        if ($categoryNames -notcontains $required) {
            throw "Expected template export category: $required"
        }
    }
    if ($result.file_count -lt 10) {
        throw "Expected template export to include at least 10 files."
    }
    if (-not (Test-Path -LiteralPath $result.manifest_path)) {
        throw "Expected manifest to be written."
    }
    if (-not (Test-Path -LiteralPath $result.copy_plan_path)) {
        throw "Expected copy plan to be written."
    }
    if (-not $result.external_write_requires_authorization) {
        throw "Expected export plan to require authorization for external writes."
    }

    Write-Host "Harness template export self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($templateExportCommand) {
        "SelfTest" {
            Invoke-HarnessTemplateExportSelfTest -RootPath $rootPath
        }
        "Export" {
            Invoke-HarnessTemplateExport -RootPath $rootPath -RunIdentifier $RunId | ConvertTo-Json -Depth 10
        }
    }
}
