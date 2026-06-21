#!/usr/bin/env bash
# =============================================================================
# Mock Feature Branch Deployment Script
# Simulates PlaaS/CloudRun deployment locally without any cloud access.
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Simulated inputs (override via env vars)
BRANCH="${BRANCH:-feature/my-test-feature}"
COMMIT_SHA="${COMMIT_SHA:-abc1234}"
ENVIRONMENT="${ENVIRONMENT:-dev}"
PLAAS_CONFIG="${REPO_ROOT}/plaas.yaml"

echo "============================================"
echo " Mock Feature Branch Deployment"
echo "============================================"
echo ""

# Step 0: Environment guard
if [[ "$ENVIRONMENT" != "dev" ]]; then
  echo -e "${RED}[ABORT] Environment '$ENVIRONMENT' is not allowed. Only 'dev' is permitted.${NC}"
  exit 1
fi

# Step 1: Verify branch pattern
echo -e "${YELLOW}[Step 1] Verifying branch pattern...${NC}"
if [[ "$BRANCH" == feature/* ]]; then
  echo -e "${GREEN}  ✓ Branch '$BRANCH' matches feature/* pattern${NC}"
else
  echo -e "${RED}  ✗ Branch '$BRANCH' does NOT match feature/* — aborting${NC}"
  exit 1
fi

# Step 2: Validate plaas.yaml
echo -e "${YELLOW}[Step 2] Validating plaas.yaml...${NC}"
if [[ -f "$PLAAS_CONFIG" ]]; then
  echo -e "${GREEN}  ✓ plaas.yaml found at $PLAAS_CONFIG${NC}"
  # Check for dev environment block
  if grep -q "dev:" "$PLAAS_CONFIG"; then
    echo -e "${GREEN}  ✓ Dev environment configuration found${NC}"
  else
    echo -e "${RED}  ✗ No 'dev' environment in plaas.yaml — aborting${NC}"
    exit 1
  fi
else
  echo -e "${RED}  ✗ plaas.yaml not found — aborting${NC}"
  exit 1
fi

# Step 3: Mock build
echo -e "${YELLOW}[Step 3] Building container image (mock)...${NC}"
BRANCH_SHORT="${BRANCH#feature/}"
IMAGE_TAG="ghcr.io/ford-innersource/sage-application:feature-${BRANCH_SHORT}-${COMMIT_SHA:0:7}"
echo "  Image tag: $IMAGE_TAG"
sleep 1
echo -e "${GREEN}  ✓ Image built successfully (simulated)${NC}"

# Step 4: Mock deploy
echo -e "${YELLOW}[Step 4] Deploying to dev environment (mock)...${NC}"
echo "  Target: CloudRun service 'sage-app-dev' in 'ford-dev-project-mock'"
echo "  Region: us-central1"
echo "  Traffic: 100% to new revision"
sleep 1
echo -e "${GREEN}  ✓ Deployment successful (simulated)${NC}"
DEPLOY_URL="https://sage-app-dev-mock-abc123.a.run.app"
echo "  URL: $DEPLOY_URL"

# Step 5: Mock health check
echo -e "${YELLOW}[Step 5] Running health check...${NC}"
echo "  Hitting $DEPLOY_URL/health ..."
sleep 1
# Simulate health check response
echo '  Response: {"status": "healthy", "environment": "dev"}'
echo -e "${GREEN}  ✓ Health check passed${NC}"

# Step 6: Summary
echo ""
echo "============================================"
echo -e "${GREEN} DEPLOYMENT COMPLETE${NC}"
echo "============================================"
echo "  Branch:      $BRANCH"
echo "  Commit:      $COMMIT_SHA"
echo "  Environment: $ENVIRONMENT"
echo "  Image:       $IMAGE_TAG"
echo "  URL:         $DEPLOY_URL"
echo "  Status:      SUCCESS"
echo "============================================"

# Output results as JSON (for CI integration testing)
cat <<EOF > "${REPO_ROOT}/.deploy-result.json"
{
  "status": "success",
  "branch": "$BRANCH",
  "commit": "$COMMIT_SHA",
  "environment": "$ENVIRONMENT",
  "image": "$IMAGE_TAG",
  "url": "$DEPLOY_URL",
  "health": "healthy",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || echo "2026-06-18T00:00:00Z")"
}
EOF
echo ""
echo "Results written to .deploy-result.json"
