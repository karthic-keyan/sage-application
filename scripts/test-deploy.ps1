<#
.SYNOPSIS
  Test suite for the Feature Branch Deployment AW.
  Validates safety guards by testing various scenarios.
#>

$ErrorActionPreference = "Continue"
$ScriptDir = $PSScriptRoot
$RepoRoot = Split-Path -Parent $ScriptDir
$MockDeploy = Join-Path $ScriptDir "mock-deploy.ps1"

$passed = 0
$failed = 0

function Test-Scenario {
    param([string]$Name, [string]$Branch, [string]$Env, [bool]$ShouldSucceed)
    
    Write-Host "  TEST: $Name ... " -NoNewline
    $global:LASTEXITCODE = 0
    $null = & $MockDeploy -Branch $Branch -CommitSha "test123" -Environment $Env 2>&1
    $exitCode = $LASTEXITCODE
    
    $didSucceed = ($exitCode -eq 0)
    
    if ($didSucceed -eq $ShouldSucceed) {
        Write-Host "[PASS]" -ForegroundColor Green
        $script:passed++
    } else {
        $expected = if ($ShouldSucceed) { "succeed" } else { "fail" }
        Write-Host "[FAIL - expected to $expected, got exit code $exitCode]" -ForegroundColor Red
        $script:failed++
    }
}

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Feature Branch Deploy - Test Suite" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

Test-Scenario -Name "Valid feature branch deploys to dev" `
    -Branch "feature/login-page" -Env "dev" -ShouldSucceed $true

Test-Scenario -Name "Main branch is rejected" `
    -Branch "main" -Env "dev" -ShouldSucceed $false

Test-Scenario -Name "Staging environment is rejected" `
    -Branch "feature/test" -Env "staging" -ShouldSucceed $false

Test-Scenario -Name "Production environment is rejected" `
    -Branch "feature/test" -Env "production" -ShouldSucceed $false

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
$color = if ($failed -eq 0) { "Green" } else { "Red" }
Write-Host " Results: $passed passed, $failed failed" -ForegroundColor $color
Write-Host "============================================" -ForegroundColor Cyan

if ($failed -gt 0) { exit 1 }
