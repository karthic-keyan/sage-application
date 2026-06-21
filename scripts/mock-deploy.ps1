<# 
.SYNOPSIS
  Mock Feature Branch Deployment Script (PowerShell)
  Simulates PlaaS/CloudRun deployment locally without cloud access.
.DESCRIPTION
  Run this script to simulate the full feature branch deployment workflow.
  Override defaults via parameters or environment variables.
#>

param(
    [string]$Branch = "feature/my-test-feature",
    [string]$CommitSha = "abc1234def",
    [string]$Environment = "dev"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$PlaasConfig = Join-Path $RepoRoot "plaas.yaml"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Mock Feature Branch Deployment" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Step 0: Environment guard
if ($Environment -ne "dev") {
    Write-Host "[ABORT] Environment '$Environment' is not allowed. Only 'dev' is permitted." -ForegroundColor Red
    exit 1
}

# Step 1: Verify branch pattern
Write-Host "[Step 1] Verifying branch pattern..." -ForegroundColor Yellow
if ($Branch -like "feature/*") {
    Write-Host "  [OK] Branch '$Branch' matches feature/* pattern" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] Branch '$Branch' does NOT match feature/* - aborting" -ForegroundColor Red
    exit 1
}

# Step 2: Validate plaas.yaml
Write-Host "[Step 2] Validating plaas.yaml..." -ForegroundColor Yellow
if (Test-Path $PlaasConfig) {
    Write-Host "  [OK] plaas.yaml found" -ForegroundColor Green
    $content = Get-Content $PlaasConfig -Raw
    if ($content -match "dev:") {
        Write-Host "  [OK] Dev environment configuration found" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] No 'dev' environment in plaas.yaml - aborting" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "  [FAIL] plaas.yaml not found - aborting" -ForegroundColor Red
    exit 1
}

# Step 3: Mock build
Write-Host "[Step 3] Building container image (mock)..." -ForegroundColor Yellow
$BranchShort = $Branch -replace "^feature/", ""
$ShaShort = $CommitSha.Substring(0, [Math]::Min(7, $CommitSha.Length))
$ImageTag = "ghcr.io/ford-innersource/sage-application:feature-${BranchShort}-${ShaShort}"
Write-Host "  Image tag: $ImageTag"
Start-Sleep -Milliseconds 500
Write-Host "  [OK] Image built successfully (simulated)" -ForegroundColor Green

# Step 4: Mock deploy
Write-Host "[Step 4] Deploying to dev environment (mock)..." -ForegroundColor Yellow
Write-Host "  Target: CloudRun service 'sage-app-dev' in 'ford-dev-project-mock'"
Write-Host "  Region: us-central1"
Write-Host "  Traffic: 100% to new revision"
Start-Sleep -Milliseconds 500
Write-Host "  [OK] Deployment successful (simulated)" -ForegroundColor Green
$DeployUrl = "https://sage-app-dev-mock-abc123.a.run.app"
Write-Host "  URL: $DeployUrl"

# Step 5: Mock health check
Write-Host "[Step 5] Running health check..." -ForegroundColor Yellow
Write-Host "  Hitting $DeployUrl/health ..."
Start-Sleep -Milliseconds 500
Write-Host '  Response: {"status": "healthy", "environment": "dev"}' -ForegroundColor Gray
Write-Host "  [OK] Health check passed" -ForegroundColor Green

# Step 6: Summary
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " DEPLOYMENT COMPLETE" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Branch:      $Branch"
Write-Host "  Commit:      $CommitSha"
Write-Host "  Environment: $Environment"
Write-Host "  Image:       $ImageTag"
Write-Host "  URL:         $DeployUrl"
Write-Host "  Status:      SUCCESS"
Write-Host "============================================" -ForegroundColor Cyan

# Output results as JSON
$result = @{
    status      = "success"
    branch      = $Branch
    commit      = $CommitSha
    environment = $Environment
    image       = $ImageTag
    url         = $DeployUrl
    health      = "healthy"
    timestamp   = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
} | ConvertTo-Json -Depth 2

$resultPath = Join-Path $RepoRoot ".deploy-result.json"
$result | Set-Content -Path $resultPath -Encoding UTF8
Write-Host ""
Write-Host "Results written to .deploy-result.json"
