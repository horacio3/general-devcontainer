# GitHub Actions CI/CD Workflows

This directory contains comprehensive GitHub Actions workflows for the Uppy-powered SPA project, providing automated deployment, testing, and security scanning across multiple environments.

## 🚀 Core Workflows

### 1. Pull Request Validation (`pr-validation.yml`)
**Triggers:** Pull requests to main/master branches
**Purpose:** Comprehensive validation of code changes before merge

**Features:**
- 🔍 Detects changes in frontend, backend, or infrastructure
- 🛡️ Security vulnerability scanning with Trivy
- 🧪 Multi-environment testing (Node.js 18 & 20)
- 📊 Code coverage reports with Codecov
- 🏗️ Build verification for all components
- 🔗 API contract validation
- 🧩 Integration testing with LocalStack
- 📋 Consolidated validation summary

**Key Components:**
- Frontend: ESLint, Prettier, TypeScript checking, Vitest tests
- Backend: ESLint, Prettier, Jest tests, Lambda packaging
- Infrastructure: Terraform validation, Terragrunt planning
- Integration: End-to-end workflow testing

### 2. Production Deployment (`deploy-main.yml`)
**Triggers:** Pushes to main/master branches, manual dispatch
**Purpose:** Automated deployment to production environment

**Deployment Flow:**
1. 🏗️ Infrastructure deployment (if changed)
2. 🔧 Backend Lambda function deployment
3. 🌐 Frontend SPA deployment to S3/CloudFront
4. 🧪 End-to-end testing
5. ✅ Deployment verification

**Features:**
- 📋 Change detection and scoped deployment
- 🔄 Automatic CloudFront cache invalidation
- 🏥 Health checks and smoke tests
- 📊 Performance validation
- 📈 Comprehensive deployment reporting

### 3. Infrastructure Management (`deploy-infrastructure.yml`)
**Triggers:** Manual dispatch, infrastructure changes
**Purpose:** Dedicated infrastructure deployment with Terragrunt

**Capabilities:**
- 🎯 Environment-specific deployments (dev/prod)
- 🛠️ Terraform plan/apply/destroy operations
- ✅ Infrastructure validation and testing
- 📊 Resource deployment verification
- 🔄 State management with S3 backend

**Environments:**
- **Development:** Auto-approve for rapid iteration
- **Production:** Manual approval gates for safety

### 4. Lambda Function Deployment (`deploy-lambda.yml`)
**Triggers:** Backend changes, manual dispatch, workflow calls
**Purpose:** Specialized Lambda function build and deployment

**Features:**
- 🎯 Selective function deployment (magic-link, sign-url, or all)
- 🏗️ TypeScript compilation and packaging
- 🧪 Function testing and validation
- 🔗 Integration testing between functions
- 📊 Health monitoring and status checks

### 5. Frontend Deployment (`deploy-frontend.yml`)
**Triggers:** Frontend changes, manual dispatch, workflow calls
**Purpose:** React SPA build and deployment to S3/CloudFront

**Pipeline:**
1. 🏗️ Vite build with environment configuration
2. 📦 S3 deployment with optimized caching
3. 🔄 CloudFront invalidation
4. 🏥 Health checks and validation
5. 🎯 Lighthouse performance auditing

**Optimization Features:**
- 📁 Static asset caching (1 year)
- 📄 HTML file caching (1 minute)
- ⚙️ Runtime configuration injection
- 📊 Build size reporting

### 6. Development Environment (`deploy-dev.yml`)
**Triggers:** Pushes to develop/dev branch, PR merges
**Purpose:** Automated development environment deployment

**Features:**
- 🔍 Smart change detection
- 🏗️ Component-specific deployment
- 🧪 Integration and performance testing
- 📊 Development environment monitoring

## 🛡️ Security & Quality

### 7. Security Scanning (`security-scan.yml`)
**Triggers:** Daily schedule, code changes, manual dispatch
**Purpose:** Comprehensive security analysis

**Scanning Types:**
- 📦 **Dependency Vulnerabilities:** NPM audit, critical/high severity blocking
- 🔐 **Secret Detection:** TruffleHog, gitleaks for exposed credentials
- 🔍 **Code Analysis:** CodeQL, Semgrep static analysis
- 🏗️ **Infrastructure Security:** Checkov, tfsec for Terraform
- 📋 **License Compliance:** Automated license checking
- 🛡️ **Container Security:** Trivy vulnerability scanning

**Reporting:**
- 📊 SARIF integration with GitHub Security tab
- 📋 Consolidated security reports
- 🚨 Critical finding notifications

### 8. Secret Management (`manage-secrets.yml`)
**Triggers:** Monthly schedule, manual dispatch
**Purpose:** Automated secret rotation and validation

**Operations:**
- 🔄 JWT secret rotation (monthly)
- 🔑 API key management
- ✅ Secret validation across environments
- 🔗 Lambda function configuration updates

## 🔧 Reusable Components

### 9. Reusable Build Workflow (`reusable-build.yml`)
**Purpose:** Standardized build process for frontend and backend

**Features:**
- 🎯 Component-specific build logic
- 📊 Test execution and coverage
- 📦 Artifact management
- 🔧 Environment configuration

## 🌍 Environment Strategy

### Development (`dev`)
- **Auto-deployment** on develop branch changes
- **Rapid iteration** with immediate feedback
- **Integration testing** with real AWS services
- **Performance monitoring**

### Production (`prod`)
- **Manual triggers** for controlled deployment
- **Comprehensive validation** before deployment
- **Health checks** and rollback capabilities
- **Performance auditing**

## 🔐 Security Configuration

### Required Secrets

#### GitHub Repository Secrets
```
AWS_ROLE_ARN                    # OIDC role for AWS access
AWS_ACCOUNT_ID                  # AWS account identifier
CODECOV_TOKEN                   # Code coverage reporting
SEMGREP_APP_TOKEN              # Security scanning (optional)
```

#### GitHub Environment Secrets

**Development Environment:**
```
S3_BUCKET_NAME                  # Dev S3 bucket
CLOUDFRONT_DISTRIBUTION_ID      # Dev CloudFront distribution
API_GATEWAY_URL                 # Dev API Gateway endpoint
FRONTEND_URL                    # Dev frontend URL
```

**Production Environment:**
```
S3_BUCKET_NAME                  # Prod S3 bucket
CLOUDFRONT_DISTRIBUTION_ID      # Prod CloudFront distribution
API_GATEWAY_URL                 # Prod API Gateway endpoint
FRONTEND_URL                    # Prod frontend URL
```

#### AWS Secrets Manager
```
uppy-spa/{env}/jwt-secret       # JWT signing secret
uppy-spa/{env}/api-keys         # Application API keys
uppy-spa/shared/api-config      # Shared configuration
```

### OIDC Configuration
The workflows use GitHub's OIDC provider for secure, short-lived AWS access without long-term credentials.

**Required AWS IAM Role Permissions:**
- S3: Full access to application buckets
- CloudFront: Invalidation permissions
- Lambda: Function management
- Secrets Manager: Secret management
- API Gateway: Deployment permissions

## 📊 Monitoring & Observability

### Workflow Metrics
- 📈 Build success rates
- ⏱️ Deployment duration
- 🧪 Test coverage trends
- 🛡️ Security scan results

### Deployment Tracking
- 📋 Component-specific deployment status
- 🔄 Change detection and scoping
- 📊 Performance impact analysis
- 🚨 Failure notifications

## 🚀 Usage Examples

### Deploy Specific Component
```bash
# Deploy only frontend to development
gh workflow run deploy-frontend.yml -f environment=dev

# Deploy only backend functions to production
gh workflow run deploy-lambda.yml -f environment=prod -f functions=all

# Deploy infrastructure changes
gh workflow run deploy-infrastructure.yml -f environment=prod -f action=apply
```

### Security Operations
```bash
# Run security scan
gh workflow run security-scan.yml -f scan_type=all

# Rotate JWT secrets
gh workflow run manage-secrets.yml -f action=rotate-jwt-secret -f environment=prod
```

### Emergency Procedures
```bash
# Emergency infrastructure destroy (use with extreme caution)
gh workflow run deploy-infrastructure.yml -f environment=dev -f action=destroy -f auto_approve=true
```

## 🛠️ Customization

### Adding New Environments
1. Create new Terragrunt environment directory
2. Add environment to workflow choice lists
3. Configure environment-specific secrets
4. Update deployment validation logic

### Adding New Security Scans
1. Add scan step to `security-scan.yml`
2. Configure SARIF upload for GitHub integration
3. Update summary reporting logic
4. Add failure notifications

### Custom Deployment Logic
1. Modify change detection patterns
2. Update component build processes
3. Add environment-specific configurations
4. Customize validation steps

## 📋 Best Practices

### Security
- 🔐 Use OIDC for AWS access (no long-term credentials)
- 🛡️ Implement least-privilege IAM policies
- 🔄 Regular secret rotation (automated)
- 📊 Continuous security scanning

### Deployment
- 🎯 Change-based deployment scoping
- 🧪 Comprehensive testing before production
- 🏥 Health checks and validation
- 🔄 Automatic rollback capabilities

### Monitoring
- 📊 Detailed deployment summaries
- 🚨 Failure notifications
- 📈 Performance tracking
- 🔍 Audit trail maintenance

## 🆘 Troubleshooting

### Common Issues

**Build Failures:**
- Check Node.js version compatibility
- Verify package-lock.json consistency
- Review test failures and coverage

**Deployment Issues:**
- Validate AWS permissions
- Check infrastructure state
- Verify secret availability

**Security Scan Failures:**
- Review vulnerability reports
- Update dependencies
- Address code security issues

### Debug Commands
```bash
# Check workflow status
gh run list --workflow=deploy-main.yml

# View logs for failed run
gh run view <run-id> --log-failed

# Re-run failed jobs
gh run rerun <run-id> --failed
```

---

## 📞 Support

For workflow issues or questions:
1. Check workflow logs and summaries
2. Review security scan reports
3. Validate environment configuration
4. Contact the development team

**Last Updated:** 2025-01-20
**Version:** 1.0.0