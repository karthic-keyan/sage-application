<#
.SYNOPSIS
  Validates the AW markdown frontmatter YAML and runs the mock deployment dry-run.
.DESCRIPTION
  This script:
  1. Extracts and validates the YAML frontmatter from the AW markdown file.
  2. Checks all required fields are present and valid.
  3. Simulates a dry-run of the deployment logic.
#>

param(
    [string]$AWFile = (Join-Path $PSScriptRoot "..\.github\copilot\agents\feature-branch-deploy.md"),
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " AW Frontmatter Validator & Dry-Run" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# --- Step 1: Read and extract frontmatter ---
Write-Host "[1/4] Reading AW file..." -ForegroundColor Yellow
$awPath = Resolve-Path $AWFile
Write-Host "  File: $awPath"

$content = Get-Content $awPath -Raw
if ($content -notmatch "^---\r?\n([\s\S]*?)\r?\n---") {
    Write-Host "  [FAIL] No YAML frontmatter found (must start with ---)" -ForegroundColor Red
    exit 1
}
$yamlBlock = $Matches[1]
Write-Host "  [OK] YAML frontmatter extracted" -ForegroundColor Green

# --- Step 2: Validate required fields ---
Write-Host "[2/4] Validating required fields..." -ForegroundColor Yellow

$requiredFields = @("name", "triggers", "environment", "permissions", "safe-outputs", "constraints")
$errors = @()

foreach ($field in $requiredFields) {
    if ($yamlBlock -match "(?m)^${field}:") {
        Write-Host "  [OK] Field '$field' present" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Field '$field' MISSING" -ForegroundColor Red
        $errors += $field
    }
}

# --- Step 3: Validate specific constraints ---
Write-Host "[3/4] Validating constraints..." -ForegroundColor Yellow

# Check trigger includes feature/*
if ($yamlBlock -match 'feature/\*') {
    Write-Host "  [OK] Trigger includes feature/* branch pattern" -ForegroundColor Green
} else {
    Write-Host "  [WARN] No feature/* branch pattern in triggers" -ForegroundColor Yellow
    $errors += "trigger-pattern"
}

# Check environment is dev only
if ($yamlBlock -match "allowed:.*dev") {
    Write-Host "  [OK] Environment restricted to dev" -ForegroundColor Green
} else {
    Write-Host "  [WARN] Environment may not be restricted to dev" -ForegroundColor Yellow
}

# Check denied environments
if ($yamlBlock -match "denied:.*(?:staging|prod)") {
    Write-Host "  [OK] Staging/prod explicitly denied" -ForegroundColor Green
} else {
    Write-Host "  [WARN] Consider explicitly denying staging/prod" -ForegroundColor Yellow
}

# Check least-privilege permissions
if ($yamlBlock -match "contents:\s*read") {
    Write-Host "  [OK] Contents permission is read-only" -ForegroundColor Green
} else {
    Write-Host "  [WARN] Contents permission may not be least-privilege" -ForegroundColor Yellow
}

if ($yamlBlock -match "deployments:\s*write") {
    Write-Host "  [OK] Deployments permission is write (required for deploy)" -ForegroundColor Green
}

# --- Step 4: Summary ---
Write-Host ""
Write-Host "[4/4] Validation Summary" -ForegroundColor Yellow
if ($errors.Count -eq 0) {
    Write-Host "  [PASS] All validations passed!" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] $($errors.Count) issue(s) found: $($errors -join ', ')" -ForegroundColor Red
    exit 1
}

# --- Dry Run ---
if ($DryRun) {
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host " DRY RUN: Simulating deployment..." -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
    
    $deployScript = Join-Path $RepoRoot "scripts\mock-deploy.ps1"
    if (Test-Path $deployScript) {
        & $deployScript -Branch "feature/dry-run-test" -CommitSha "dryrun00" -Environment "dev"
    } else {
        Write-Host "  [SKIP] mock-deploy.ps1 not found, skipping simulation" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Done." -ForegroundColor Green
