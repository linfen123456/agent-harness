param(
    [ValidateSet("SelfTest", "Check")]
    [string]$Command = "SelfTest",

    [string]$Root = ".",
    [switch]$DependencyApproved,
    [switch]$LicenseReviewed,
    [switch]$SecurityReviewed,
    [switch]$ExternalCiAvailable
)

$ErrorActionPreference = "Stop"

$yamlReadinessCommand = $Command
$rootPath = (Resolve-Path -Path $Root).Path
. (Join-Path $rootPath "scripts/harness/config-schema.ps1")

function Invoke-HarnessYamlParserReadinessCheck {
    param(
        [string]$RootPath = $rootPath,
        [bool]$HasDependencyApproval = $false,
        [bool]$HasLicenseReview = $false,
        [bool]$HasSecurityReview = $false,
        [bool]$HasExternalCi = $false
    )

    $schemaResult = Invoke-HarnessConfigSchemaCheck -RootPath $RootPath
    $blockers = @()
    if (-not $HasDependencyApproval) {
        $blockers += "dependency_approval_required"
    }
    if (-not $HasLicenseReview) {
        $blockers += "license_review_required"
    }
    if (-not $HasSecurityReview) {
        $blockers += "security_review_required"
    }
    if (-not $HasExternalCi) {
        $blockers += "external_ci_or_equivalent_validation_required"
    }

    $formalParserReady = ($schemaResult.valid -and $blockers.Count -eq 0)

    return [ordered]@{
        constrained_parser_valid = [bool]$schemaResult.valid
        constrained_checked_files = [int]$schemaResult.checked_files
        formal_parser_ready = [bool]$formalParserReady
        migration_blockers = @($blockers)
        recommended_action = if ($formalParserReady) { "proceed_with_parser_spike" } else { "keep_constrained_parser_with_schema_guard" }
        residual_risk = if ($formalParserReady) { "" } else { "Formal YAML parser migration requires approved dependency, reviews and external CI or equivalent validation." }
    }
}

function Invoke-HarnessYamlParserReadinessSelfTest {
    param([string]$RootPath = $rootPath)

    $default = Invoke-HarnessYamlParserReadinessCheck -RootPath $RootPath
    if (-not $default.constrained_parser_valid -or $default.constrained_checked_files -ne 4) {
        throw "Expected current Harness YAML templates to remain valid for constrained parser."
    }
    if ($default.formal_parser_ready) {
        throw "Expected formal parser migration to be blocked without approvals."
    }
    foreach ($requiredBlocker in @("dependency_approval_required", "license_review_required", "security_review_required", "external_ci_or_equivalent_validation_required")) {
        if ($default.migration_blockers -notcontains $requiredBlocker) {
            throw "Expected migration blocker: $requiredBlocker"
        }
    }

    $approved = Invoke-HarnessYamlParserReadinessCheck -RootPath $RootPath -HasDependencyApproval $true -HasLicenseReview $true -HasSecurityReview $true -HasExternalCi $true
    if (-not $approved.formal_parser_ready -or $approved.migration_blockers.Count -ne 0) {
        throw "Expected formal parser migration to be ready when all approvals are present."
    }

    Write-Host "YAML parser readiness self-test passed."
}

if ($MyInvocation.InvocationName -ne ".") {
    switch ($yamlReadinessCommand) {
        "SelfTest" {
            Invoke-HarnessYamlParserReadinessSelfTest -RootPath $rootPath
        }
        "Check" {
            Invoke-HarnessYamlParserReadinessCheck -RootPath $rootPath -HasDependencyApproval $DependencyApproved.IsPresent -HasLicenseReview $LicenseReviewed.IsPresent -HasSecurityReview $SecurityReviewed.IsPresent -HasExternalCi $ExternalCiAvailable.IsPresent | ConvertTo-Json -Depth 8
        }
    }
}
