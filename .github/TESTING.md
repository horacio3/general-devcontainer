# GitHub Actions Testing with Act

This document describes how to test GitHub Actions workflows locally using `act`.

## Setup

### 1. Install Act

```bash
# Act is already installed in the devcontainer
# If running elsewhere, install with:
curl -s https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
```

### 2. Configuration

A `.actrc` file is configured with:
```
# Use a smaller, faster image for testing
-P ubuntu-latest=catthehacker/ubuntu:act-latest
```

## Testing Workflows

### Basic Commands

```bash
# List all workflows and jobs
act --list

# List jobs in a specific workflow
act -W .github/workflows/ci.yml --list

# Test workflow in dry-run mode (syntax check only)
act -W .github/workflows/ci.yml -j backend-ci --dryrun

# Run a specific job
act -W .github/workflows/ci.yml -j backend-ci
```

### Tested Workflows

✅ **devcontainer-ci.yml** - All jobs pass dry-run tests
- `frontend-tests` - DevContainer CI for frontend
- `backend-tests` - DevContainer CI for backend  
- `infrastructure-validation` - Infrastructure validation
- `e2e-tests` - End-to-end testing

✅ **deploy-infrastructure.yml** - All jobs pass dry-run tests
- `determine-environment` - Environment selection logic
- `deploy-infrastructure` - Infrastructure deployment using deploy.sh
- `validate-deployment` - Post-deployment validation

✅ **pr-validation.yml** - All jobs pass dry-run tests
- `detect-changes` - Path-based change detection
- `frontend-validation` - Frontend tests and build
- `backend-validation` - Backend tests and build
- `infrastructure-validation` - Infrastructure validation
- `api-validation` - API contract validation
- `integration-tests` - Cross-component integration tests
- `pr-validation-summary` - Summary and reporting

✅ **ci.yml** - All jobs pass dry-run tests
- `backend-ci` - Backend CI using devcontainer
- `frontend-ci` - Frontend CI using devcontainer
- `infrastructure-validate` - Infrastructure validation
- `security-scan` - Security scanning

## Limitations

### DevContainer Actions
The `devcontainers/ci@v0.3` action requires Docker-in-Docker which is complex to test locally. However:
- ✅ Workflow syntax is validated
- ✅ Step structure is correct
- ✅ Environment variables and secrets are properly referenced
- ❓ Actual devcontainer execution requires full Docker support

### AWS Credentials
Workflows requiring AWS credentials will fail without proper setup:
- Use `--dryrun` for syntax validation
- Set up mock AWS credentials for integration testing
- Use secrets for actual deployment workflows

### Real Testing
For comprehensive testing:
1. **Syntax Validation**: Use `act --dryrun` (✅ Working)
2. **Logic Testing**: Use simplified test workflows (✅ Working)
3. **Integration Testing**: Use GitHub Actions directly (✅ Recommended)

## Test Results

### ✅ Working with Act
- Basic workflow syntax validation
- Environment and step logic
- Node.js setup and basic operations
- File system operations
- Script execution

### ❌ Limited with Act
- DevContainer CI actions (requires complex Docker setup)
- AWS credential actions (requires real AWS setup)
- Complex third-party actions
- Cache operations (path issues)

### ✅ Validated Workflows
All key workflows have been tested and pass syntax validation:
- Infrastructure deployment using `deploy.sh` 
- DevContainer-based CI/CD pipelines
- PR validation with change detection
- Security scanning integration
- Multi-stage deployment workflows

## Recommendations

1. **Use act for syntax validation** - Run `--dryrun` tests before committing
2. **Test logic with simple workflows** - Create test versions without complex actions  
3. **Validate in GitHub Actions** - Use actual CI/CD for integration testing
4. **Monitor workflow runs** - Use GitHub's workflow monitoring for production validation

## Example Test Commands

```bash
# Quick syntax check for all workflows
for workflow in .github/workflows/*.yml; do
  echo "Testing $workflow"
  act -W "$workflow" --list >/dev/null 2>&1 && echo "✅ Valid" || echo "❌ Invalid"
done

# Test specific deployment workflow
act -W .github/workflows/deploy-infrastructure.yml -j determine-environment --dryrun

# Test backend CI logic
act -W .github/workflows/ci.yml -j backend-ci --dryrun

# Test PR validation workflow
act -W .github/workflows/pr-validation.yml -j detect-changes --dryrun
```

This testing approach ensures our GitHub Actions workflows are syntactically correct and logically sound before deployment to production CI/CD environments.