# Test Report

## Results

| Command | Result | Evidence |
| --- | --- | --- |
| `pilot-simulation-validation.ps1 -Command SelfTest -Root .` | PASS | Pilot simulation validation self-test passed |
| `pilot-simulation-validation.ps1 -Command Check -Root .` | PASS | `verdict=PASS`, `test_level=SIMULATED_LOCAL_EQUIVALENT`, `ci_tests=7`, `ci_failed=0` |
| `completion-readiness.ps1 -Command Check -Root .` | PASS | `verdict=SIMULATED_PASS_REAL_EXTERNAL_PENDING` |
| `validate-harness.ps1 -Root .` | PASS | Checked files 44, directories 10 |
| `regression-check.ps1 -Root . -RunId task-042-final-rerun` | PASS | 23 checks, 0 failed |

## Test Degree

- `test_level`: `SIMULATED_LOCAL_EQUIVALENT`
- `real_external_verified`: `false`
- `real_external_coverage`: `none`
