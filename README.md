# Feature Branch Deployment — Local Test Setup

## Folder Structure

```
sage-application/
├── .github/
│   └── copilot/
│       └── agents/
│           └── feature-branch-deploy.md   ← AW instruction file
├── scripts/
│   ├── mock-deploy.ps1                    ← PowerShell mock deployer
│   ├── mock-deploy.sh                     ← Bash mock deployer
│   ├── validate-aw.ps1                    ← Frontmatter validator
│   └── test-deploy.ps1                    ← Test suite
├── src/
│   └── server.js                          ← Minimal app for health check
├── Dockerfile
├── package.json
├── plaas.yaml                             ← PlaaS environment config
└── README.md                              ← This file
```

## Quick Start

### 1. Validate the AW Frontmatter

```powershell
cd sage-application
.\scripts\validate-aw.ps1
```

This extracts the YAML frontmatter from the AW file and checks:
- All required fields (`name`, `triggers`, `environment`, `permissions`, `safe-outputs`, `constraints`)
- Branch pattern includes `feature/*`
- Environment is restricted to `dev` with staging/prod denied
- Permissions follow least-privilege

### 2. Run a Mock Deployment (Dry Run)

```powershell
# Full validation + dry run
.\scripts\validate-aw.ps1 -DryRun

# Or run the mock deployer directly
.\scripts\mock-deploy.ps1 -Branch "feature/my-feature" -CommitSha "abc1234" -Environment "dev"
```

### 3. Run the Test Suite

```powershell
.\scripts\test-deploy.ps1
```

Tests safety guards:
- ✅ Valid feature branch → deploys to dev
- ❌ Non-feature branch → rejected
- ❌ Staging environment → rejected
- ❌ Production environment → rejected

### 4. Test the App Locally (Optional)

```powershell
cd sage-application
npm start
# Visit http://localhost:8080/health
```

## AW Frontmatter Fields Explained

| Field | Purpose |
|-------|---------|
| `name` | Unique identifier for the workflow |
| `description` | Human-readable summary of what the agent does |
| `triggers` | Events that activate the agent (push, PR) |
| `triggers.branches` | Branch patterns that match (`feature/*`) |
| `environment.name` | Target GitHub Environment |
| `environment.allowed` | Whitelist of permitted environments |
| `environment.denied` | Blacklist of forbidden environments |
| `permissions` | GitHub token scope (least-privilege) |
| `safe-outputs` | What the agent is allowed to produce |
| `constraints` | Operational limits (retries, timeout, rollback) |
| `expected-results` | Success/failure criteria for validation |

## Offline Validation Without YAML Parser

If you don't have a YAML parser installed, the `validate-aw.ps1` script uses regex-based checks. For strict YAML validation:

```powershell
# Install powershell-yaml module (one-time)
Install-Module -Name powershell-yaml -Scope CurrentUser

# Then validate
$content = Get-Content .github\copilot\agents\feature-branch-deploy.md -Raw
$yaml = ($content -split "---")[1]
$parsed = ConvertFrom-Yaml $yaml
$parsed | Format-List
```

## How This Maps to Real Deployment

| Local Mock | Real Pipeline |
|-----------|---------------|
| `mock-deploy.ps1` | PlaaS GHA deploy action |
| `echo "built"` | `docker build` + `docker push` |
| Sleep + print URL | CloudRun revision deployment |
| Regex health check | HTTP GET to `/health` endpoint |
| `.deploy-result.json` | GitHub Deployment status API |
