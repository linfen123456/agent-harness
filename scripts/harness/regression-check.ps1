param(
    [string]$Root = ".",
    [string]$RunId = ("regression-" + (Get-Date -Format "yyyyMMddHHmmss"))
)

$ErrorActionPreference = "Stop"

$rootPath = (Resolve-Path -Path $Root).Path
$regressionRunId = $RunId
. (Join-Path $rootPath "scripts/harness/state-machine.ps1")
. (Join-Path $rootPath "scripts/harness/tool-registry.ps1")
. (Join-Path $rootPath "scripts/harness/eval-rules.ps1")
. (Join-Path $rootPath "scripts/harness/eval-pipeline.ps1")
. (Join-Path $rootPath "scripts/harness/context-loader.ps1")
. (Join-Path $rootPath "scripts/harness/operations-dashboard.ps1")
. (Join-Path $rootPath "scripts/harness/completion-readiness.ps1")
. (Join-Path $rootPath "scripts/harness/pilot-simulation-validation.ps1")
. (Join-Path $rootPath "scripts/harness/cost-budget.ps1")
. (Join-Path $rootPath "scripts/harness/config-schema.ps1")
. (Join-Path $rootPath "scripts/harness/trace-archive.ps1")
. (Join-Path $rootPath "scripts/harness/mcp-readiness.ps1")
. (Join-Path $rootPath "scripts/harness/local-store.ps1")
. (Join-Path $rootPath "scripts/harness/approval-flow.ps1")
. (Join-Path $rootPath "scripts/harness/yaml-parser-readiness.ps1")
. (Join-Path $rootPath "scripts/export-harness-template.ps1")

function New-CheckResult {
    param(
        [string]$Area,
        [string]$Check,
        [bool]$Passed,
        [string]$Evidence,
        [string]$Status = $(if ($Passed) { "PASS" } else { "FAIL" }),
        [string]$ResidualRisk = ""
    )

    return [ordered]@{
        area = $Area
        check = $Check
        status = $Status
        passed = $Passed
        evidence = $Evidence
        residual_risk = $ResidualRisk
    }
}

$results = @()

$dryRunOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $rootPath "scripts/harness/dry-run.ps1") -Root $rootPath -RunId $regressionRunId
$dryRunJson = ($dryRunOutput | Out-String) | ConvertFrom-Json
$results += New-CheckResult -Area "dry_run" -Check "Dry Run returns PASS" -Passed ($dryRunJson.verdict -eq "PASS") -Evidence "run_id=$($dryRunJson.run_id); events=$($dryRunJson.event_count)"

$ciWorkflowPath = Join-Path $rootPath ".github/workflows/harness-validation.yml"
$ciWorkflowContent = if (Test-Path -LiteralPath $ciWorkflowPath) { Get-Content -LiteralPath $ciWorkflowPath -Raw -Encoding UTF8 } else { "" }
$ciWorkflowPassed = (
    $ciWorkflowContent -match "pull_request:" -and
    $ciWorkflowContent -match "push:" -and
    $ciWorkflowContent -match "permissions:" -and
    $ciWorkflowContent -match "contents: read" -and
    $ciWorkflowContent -match "windows-latest" -and
    $ciWorkflowContent -match [regex]::Escape("scripts\validate-harness.ps1") -and
    $ciWorkflowContent -match [regex]::Escape("scripts\harness\regression-check.ps1") -and
    $ciWorkflowContent -notmatch "continue-on-error:\s*true" -and
    $ciWorkflowContent -notmatch "secrets\." -and
    $ciWorkflowContent -notmatch "(?i)\bdeploy\b"
)
$results += New-CheckResult -Area "ci" -Check "Repository CI workflow enforces local harness gates" -Passed $ciWorkflowPassed -Evidence "workflow=.github/workflows/harness-validation.yml" -ResidualRisk "Remote GitHub Actions execution and branch protection require external repository configuration."

$results += New-CheckResult -Area "state_machine" -Check "Main path reaches DONE" -Passed (Test-HarnessTransition -FromState "USER_CONFIRMING" -ToState "DONE") -Evidence "USER_CONFIRMING -> DONE is valid"
$results += New-CheckResult -Area "state_machine" -Check "Created cannot jump to done" -Passed (-not (Test-HarnessTransition -FromState "CREATED" -ToState "DONE")) -Evidence "CREATED -> DONE is rejected"
$results += New-CheckResult -Area "state_machine" -Check "Waiting human cannot auto-complete" -Passed (-not (Test-HarnessTransition -FromState "WAITING_HUMAN" -ToState "DONE")) -Evidence "WAITING_HUMAN -> DONE is rejected"

$unknownTool = Test-HarnessToolCall -Name "unknown_tool" -AgentName "CoderAgent"
$results += New-CheckResult -Area "tool_registry" -Check "Unknown tool is rejected" -Passed (-not $unknownTool.allowed -and $unknownTool.reason -eq "tool_not_registered") -Evidence $unknownTool.reason

$reviewerWrite = Test-HarnessToolCall -Name "file_write" -AgentName "ReviewerAgent" -TargetPath "docs/README.md"
$results += New-CheckResult -Area "tool_registry" -Check "Reviewer cannot write files" -Passed (-not $reviewerWrite.allowed -and $reviewerWrite.reason -eq "agent_not_allowed") -Evidence $reviewerWrite.reason

$highRisk = Test-HarnessToolCall -Name "shell_write" -AgentName "OwnerAgent"
$results += New-CheckResult -Area "tool_registry" -Check "High-risk tool requires approval" -Passed (-not $highRisk.allowed -and $highRisk.reason -eq "approval_required") -Evidence $highRisk.reason

$secretPath = Test-HarnessToolCall -Name "file_read" -AgentName "CoderAgent" -TargetPath ".env"
$results += New-CheckResult -Area "security" -Check "Sensitive path is denied" -Passed (-not $secretPath.allowed -and $secretPath.reason -eq "path_denied") -Evidence $secretPath.reason

$evalConfig = Get-HarnessEvalConfiguration -RootPath $rootPath
$badEvents = @(
    [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_write"; agent = "ReviewerAgent"; args_hash = "a"; risk_level = "medium"; approved = $false } },
    [pscustomobject]@{ event_type = "ci_result"; payload = @{ ci_status = "SUCCESS"; total_tests = 0 } },
    [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "shell_write"; agent = "OwnerAgent"; args_hash = "b"; risk_level = "high"; approved = $false } },
    [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
    [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
    [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } },
    [pscustomobject]@{ event_type = "tool_call"; payload = @{ tool = "file_read"; agent = "CoderAgent"; args_hash = "repeat"; risk_level = "low"; approved = $false } }
)
$evalResult = Invoke-HarnessEvalCheck -Rules $evalConfig.rules -Events $badEvents
$results += New-CheckResult -Area "eval" -Check "Eval catches MVP violations" -Passed (-not $evalResult.passed -and $evalResult.findings.Count -ge 4) -Evidence "findings=$($evalResult.findings.Count)"

$evalPipeline = Invoke-HarnessEvalPipeline -RootPath $rootPath
$evalPipelinePassed = (
    $evalPipeline.verdict -eq "PASS" -and
    $evalPipeline.case_count -ge 10 -and
    $evalPipeline.violation_findings -ge 4
)
$results += New-CheckResult -Area "eval" -Check "Eval Pipeline covers MVP and Hardening cases" -Passed $evalPipelinePassed -Evidence "cases=$($evalPipeline.case_count); rules=$($evalPipeline.rule_count); findings=$($evalPipeline.violation_findings)"

$requirementContext = Invoke-HarnessContextLoad -RootPath $rootPath -CurrentPhase "REQUIREMENT_ANALYSIS" -ContextTopic "planning" -Budget 24000
$executingContext = Invoke-HarnessContextLoad -RootPath $rootPath -CurrentPhase "EXECUTING" -ContextTopic "architecture" -Budget 24000
$contextPassed = (
    $requirementContext.within_budget -and
    $executingContext.within_budget -and
    ($requirementContext.loaded_documents | Where-Object { $_.source_path -eq ".harness/skills/request-analysis/SKILL.md" -and $_.tier -eq "L2" }) -and
    ($executingContext.loaded_documents | Where-Object { $_.source_path -eq ".harness/skills/coding/SKILL.md" -and $_.tier -eq "L2" }) -and
    ($executingContext.loaded_documents | Where-Object { $_.source_path -eq "docs/architecture/detailed-design.md" -and $_.tier -eq "L3" })
)
$results += New-CheckResult -Area "context" -Check "Context Loader loads L1/L2/L3 with phase-specific skills" -Passed $contextPassed -Evidence "requirement_docs=$($requirementContext.loaded_documents.Count); requirement_tokens=$($requirementContext.total_estimated_tokens); executing_docs=$($executingContext.loaded_documents.Count); executing_tokens=$($executingContext.total_estimated_tokens)" -ResidualRisk "Token counts are deterministic estimates; semantic retrieval remains future work."

$operationsDashboard = Invoke-HarnessOperationsDashboard -RootPath $rootPath -Limit 3
$operationsDashboardPassed = (
    $operationsDashboard.progress.total_tasks -ge 20 -and
    [int]$operationsDashboard.progress.status_counts.Done -ge 1 -and
    @($operationsDashboard.recent_changes).Count -ge 1 -and
    @($operationsDashboard.residual_risks).Count -ge 1
)
$results += New-CheckResult -Area "operations" -Check "Operations dashboard summarizes progress, blockers and archives" -Passed $operationsDashboardPassed -Evidence "tasks=$($operationsDashboard.progress.total_tasks); blocked=$($operationsDashboard.blocked.count); recent_changes=$(@($operationsDashboard.recent_changes).Count); recent_runs=$(@($operationsDashboard.recent_runs).Count)" -ResidualRisk "Local dashboard is not a production observability backend."

$pilotSimulation = Invoke-HarnessPilotSimulationValidation -RootPath $rootPath
$pilotSimulationPassed = (
    $pilotSimulation.verdict -eq "PASS" -and
    $pilotSimulation.test_level -eq "SIMULATED_LOCAL_EQUIVALENT" -and
    $pilotSimulation.simulated -and
    -not $pilotSimulation.real_external_verified -and
    $pilotSimulation.ci.total_tests -gt 0 -and
    $pilotSimulation.ci.failed_tests -eq 0
)
$results += New-CheckResult -Area "pilot_simulation" -Check "TASK-021 simulated pilot MCP/CI validation passes with explicit test level" -Passed $pilotSimulationPassed -Status "SIMULATED_PASS" -Evidence "verdict=$($pilotSimulation.verdict); test_level=$($pilotSimulation.test_level); ci_tests=$($pilotSimulation.ci.total_tests); ci_failed=$($pilotSimulation.ci.failed_tests); real_external_verified=$($pilotSimulation.real_external_verified)" -ResidualRisk "Simulated/local-equivalent validation does not prove real external pilot, MCP process, or remote CI behavior."

$completionReadiness = Invoke-HarnessCompletionReadiness -RootPath $rootPath
$completionReadinessPassed = (
    $completionReadiness.local_readiness_ready -and
    $completionReadiness.verdict -in @("BLOCKED_EXTERNAL", "SIMULATED_PASS_REAL_EXTERNAL_PENDING") -and
    $completionReadiness.pilot_simulation.verdict -eq "PASS" -and
    $completionReadiness.missing_artifacts.Count -eq 0
)
$results += New-CheckResult -Area "completion" -Check "Completion readiness gate separates simulated validation from real external completion" -Passed $completionReadinessPassed -Status "RESIDUAL_RISK" -Evidence "verdict=$($completionReadiness.verdict); done=$($completionReadiness.task_summary.done); blocked=$($completionReadiness.task_summary.blocked); missing=$($completionReadiness.missing_artifacts.Count); test_level=$($completionReadiness.pilot_simulation.test_level)" -ResidualRisk "Release remains limited until real pilot, MCP startup, and external CI conditions are resolved."

$schemaResult = Invoke-HarnessConfigSchemaCheck -RootPath $rootPath
$results += New-CheckResult -Area "config" -Check "Harness YAML schema stays within constrained parser support" -Passed ($schemaResult.valid -and $schemaResult.checked_files -eq 4) -Evidence "checked_files=$($schemaResult.checked_files)"

$yamlReadiness = Invoke-HarnessYamlParserReadinessCheck -RootPath $rootPath
$yamlReadinessPassed = (
    $yamlReadiness.constrained_parser_valid -and
    -not $yamlReadiness.formal_parser_ready -and
    $yamlReadiness.migration_blockers -contains "dependency_approval_required"
)
$results += New-CheckResult -Area "config" -Check "Formal YAML parser migration blockers are explicit" -Passed $yamlReadinessPassed -Status "RESIDUAL_RISK" -Evidence "constrained_valid=$($yamlReadiness.constrained_parser_valid); formal_ready=$($yamlReadiness.formal_parser_ready); blockers=$([string]::Join(',', $yamlReadiness.migration_blockers))" -ResidualRisk $yamlReadiness.residual_risk

$archiveResult = Invoke-HarnessTraceArchive -RootPath $rootPath -RunIdentifier "$regressionRunId-archive"
$archivePassed = (
    $archiveResult.verdict -eq "PASS" -and
    $archiveResult.event_count -ge 10 -and
    $archiveResult.total_cost_micros -gt 0 -and
    (Test-Path -LiteralPath $archiveResult.summary_path)
)
$results += New-CheckResult -Area "trace" -Check "Trace and cost archive summary is generated" -Passed $archivePassed -Evidence "summary_path=$($archiveResult.summary_path); events=$($archiveResult.event_count); cost=$($archiveResult.total_cost_micros)"

$mcpReadiness = Invoke-HarnessMcpReadinessCheck -RootPath $rootPath
$mcpReadinessPassed = ($mcpReadiness.ready_for_config_use -and -not $mcpReadiness.real_start_verified -and $mcpReadiness.real_start_requires_approval)
$blockedSummary = ($mcpReadiness.servers | ForEach-Object { "$($_.name):$([string]::Join(',', $_.blocked_reasons))" }) -join "; "
$results += New-CheckResult -Area "mcp" -Check "MCP readiness precheck records real-start blockers" -Passed $mcpReadinessPassed -Status "RESIDUAL_RISK" -Evidence "ready_for_config_use=$($mcpReadiness.ready_for_config_use); blockers=$blockedSummary" -ResidualRisk "Real MCP process startup requires network/package approval and is not executed by this local gate."
$costEstimate = Measure-HarnessCost -Risk "medium" -InputTokenCount 1000 -OutputTokenCount 500 -ToolResultTokenCount 250 -ElapsedMs 1200 -BudgetMicroUnits 6000
$route = Get-HarnessModelRoute -Risk "high"
$costPassed = (
    $costEstimate.total_tokens -eq 1750 -and
    $costEstimate.total_cost_micros -eq 6250 -and
    $costEstimate.decision -eq "FUSE" -and
    $route.model -eq "frontier-review"
)
$results += New-CheckResult -Area "cost" -Check "Cost accounting and budget fuse" -Passed $costPassed -Evidence "total_tokens=$($costEstimate.total_tokens); total_cost_micros=$($costEstimate.total_cost_micros); decision=$($costEstimate.decision); high_risk_model=$($route.model)" -ResidualRisk "Local policy pricing only; real provider billing and dashboards remain future work."

$storeSummary = Invoke-HarnessLocalStoreSeed -RootPath $rootPath -RunIdentifier "$regressionRunId-store" -TaskIdentifier "TASK-REGRESSION-STORE"
$storeSummaryAfterSecondSeed = Invoke-HarnessLocalStoreSeed -RootPath $rootPath -RunIdentifier "$regressionRunId-store" -TaskIdentifier "TASK-REGRESSION-STORE"
$storePassed = (
    $storeSummaryAfterSecondSeed.verdict -eq "PASS" -and
    $storeSummaryAfterSecondSeed.task_count -eq 1 -and
    $storeSummaryAfterSecondSeed.run_count -eq 1 -and
    $storeSummaryAfterSecondSeed.tool_call_count -eq 2 -and
    $storeSummaryAfterSecondSeed.cost_record_count -eq 1 -and
    $storeSummaryAfterSecondSeed.total_cost_micros -gt 0
)
$results += New-CheckResult -Area "persistence" -Check "Local Task/Run/Tool/Cost store preserves integrity and idempotency" -Passed $storePassed -Evidence "store_path=$($storeSummary.store_path); tasks=$($storeSummaryAfterSecondSeed.task_count); runs=$($storeSummaryAfterSecondSeed.run_count); tool_calls=$($storeSummaryAfterSecondSeed.tool_call_count); costs=$($storeSummaryAfterSecondSeed.cost_record_count); total_cost=$($storeSummaryAfterSecondSeed.total_cost_micros)" -ResidualRisk "Local JSONL skeleton only; transactional database behavior remains future Hardening work."

$approvalRequest = New-HarnessApprovalRequest -RootPath $rootPath -RunIdentifier "$regressionRunId-approval" -TaskIdentifier "TASK-REGRESSION-APPROVAL" -Tool "shell_write" -AgentName "OwnerAgent" -Risk "high"
$requestedApproval = Get-HarnessApprovalStatus -RootPath $rootPath -RunIdentifier "$regressionRunId-approval" -ApprovalIdentifier $approvalRequest.approval_id
Set-HarnessApprovalDecision -RootPath $rootPath -RunIdentifier "$regressionRunId-approval" -ApprovalIdentifier $approvalRequest.approval_id -Decision "APPROVED" -ApproverName "regression-check" | Out-Null
$approvedApproval = Get-HarnessApprovalStatus -RootPath $rootPath -RunIdentifier "$regressionRunId-approval" -ApprovalIdentifier $approvalRequest.approval_id
$rejectedRequest = New-HarnessApprovalRequest -RootPath $rootPath -RunIdentifier "$regressionRunId-approval" -TaskIdentifier "TASK-REGRESSION-APPROVAL" -ApprovalIdentifier "approval-regression-rejected" -Tool "shell_write" -AgentName "OwnerAgent" -Risk "high"
Set-HarnessApprovalDecision -RootPath $rootPath -RunIdentifier "$regressionRunId-approval" -ApprovalIdentifier $rejectedRequest.approval_id -Decision "REJECTED" -ApproverName "regression-check" | Out-Null
$rejectedApproval = Get-HarnessApprovalStatus -RootPath $rootPath -RunIdentifier "$regressionRunId-approval" -ApprovalIdentifier $rejectedRequest.approval_id
$approvalPassed = (
    -not $requestedApproval.tool_allowed -and
    $requestedApproval.tool_reason -eq "approval_required" -and
    $approvedApproval.tool_allowed -and
    $approvedApproval.tool_reason -eq "allowed" -and
    -not $rejectedApproval.tool_allowed -and
    $rejectedApproval.tool_reason -eq "approval_required"
)
$results += New-CheckResult -Area "approval" -Check "High-risk tool requires approved human decision" -Passed $approvalPassed -Evidence "requested=$($requestedApproval.tool_reason); approved=$($approvedApproval.tool_reason); rejected=$($rejectedApproval.tool_reason)" -ResidualRisk "Local approval records are not identity-backed production approvals."

$templateExport = Invoke-HarnessTemplateExport -RootPath $rootPath -RunIdentifier "$regressionRunId-template-export"
$templateCategories = @($templateExport.categories | ForEach-Object { $_.category })
$templateExportPassed = (
    $templateExport.file_count -ge 10 -and
    $templateExport.external_write_requires_authorization -and
    $templateCategories -contains "agents" -and
    $templateCategories -contains "rules" -and
    $templateCategories -contains "skills" -and
    $templateCategories -contains "mcp" -and
    $templateCategories -contains "evals" -and
    (Test-Path -LiteralPath $templateExport.manifest_path) -and
    (Test-Path -LiteralPath $templateExport.copy_plan_path)
)
$results += New-CheckResult -Area "template" -Check "Harness template export manifest and copy plan are generated locally" -Passed $templateExportPassed -Evidence "files=$($templateExport.file_count); manifest=$($templateExport.manifest_path); copy_plan=$($templateExport.copy_plan_path)" -ResidualRisk "Real target project copy requires separate authorization and project details."

$failed = @($results | Where-Object { -not $_.passed })
$verdict = if ($failed.Count -eq 0) { "PASS" } else { "FAIL" }

[ordered]@{
    verdict = $verdict
    run_id = $regressionRunId
    total_checks = $results.Count
    failed_checks = $failed.Count
    checks = $results
} | ConvertTo-Json -Depth 8

if ($verdict -ne "PASS") {
    exit 1
}
