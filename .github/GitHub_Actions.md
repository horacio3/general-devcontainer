# GitHub Actions CI/CD Configuration

This directory contains GitHub Actions workflows that use the official `devcontainers/ci` action to run in the exact same devcontainer environment as local development.

## Workflow Overview

### Core CI Workflows

- **`devcontainer-ci.yml`** - Primary CI workflow using `devcontainers/ci@v0.3`
- **`ci.yml`** - Traditional CI workflow updated to use devcontainers/ci
- **`pr-validation.yml`** - PR validation workflow with devcontainer integration
- **`e2e-tests.yml`** - End-to-end tests running in devcontainer

### DevContainer Integration

All workflows now use the official `devcontainers/ci` GitHub Action:
```yaml
- name: Run Tests in DevContainer
  uses: devcontainers/ci@v0.3
  with:
    runCmd: |
      npm ci
      npm test
```

### Key Features

1. **Perfect Environment Consistency**: Uses exact same devcontainer as local development
2. **Zero Configuration**: No need to manually install dependencies or configure tools
3. **All Tools Available**: Terraform, Terragrunt, AWS CLI, Python, etc. pre-installed
4. **Matrix Testing**: Multiple Node.js versions (18, 20) where applicable
5. **Artifact Management**: Build outputs uploaded with retention policies
6. **Coverage Reporting**: Integrated Codecov uploads

### DevContainer-Specific Workflows

The `devcontainer-ci.yml` workflow provides comprehensive testing:

1. **Frontend Tests**: Runs lint, typecheck, tests, and build
2. **Backend Tests**: Runs lint, tests with coverage, build, and package
3. **Infrastructure Validation**: Terraform format checks and validation
4. **E2E Tests**: Playwright tests with browser automation

### Benefits

- **100% Reproducible**: Identical environment locally and in CI
- **Zero Drift**: No differences between local dev and CI environments
- **Simplified Maintenance**: Single source of truth for environment configuration
- **Faster Setup**: No need to install and configure tools in CI
- **Secure**: Controlled environment with pinned tool versions

### Workflow Structure

Each workflow follows this pattern:
```yaml
steps:
  - name: Checkout code
    uses: actions/checkout@v4
  
  - name: Run in DevContainer
    uses: devcontainers/ci@v0.3
    with:
      runCmd: |
        cd component
        npm ci
        npm run test
```

### Usage

The workflows automatically trigger on:
- Push to main/master/develop branches
- Pull requests to main/master branches
- Manual workflow dispatch

For local testing that matches CI exactly:
```bash
# Open in VS Code devcontainer or
# Use devcontainer CLI
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . npm test
```

### Troubleshooting

If CI fails but works locally:
1. Ensure your local devcontainer is up to date: `devcontainer build --workspace-folder .`
2. Check the devcontainer configuration in `.devcontainer/devcontainer.json`
3. Verify the command works in your local devcontainer terminal

The CI environment will be identical to your local devcontainer.

## Migration Notes

This configuration has been updated from custom container images to use the official `devcontainers/ci` action, providing:
- Better reliability and maintenance
- Automatic devcontainer feature support
- Simpler workflow configuration
- Perfect environment parity with local development