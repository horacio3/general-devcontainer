# Platform Engineering Documentation

Comprehensive implementation guides and code examples for building internal developer platforms following Zach Davis's approach.

## Documentation Structure

### 🏗️ [Platform Architecture](./architecture/)
- [API Design Patterns](./architecture/api-patterns.md) - RESTful and GraphQL platform APIs
- [Infrastructure Abstractions](./architecture/infrastructure.md) - Terraform, Crossplane, Kubernetes
- [GitOps Implementation](./architecture/gitops.md) - Repository structure and workflows

### 📚 [Golden Path Templates](./templates/)
- [Service Templates](./templates/service-templates.md) - Microservice and frontend templates
- [Infrastructure Templates](./templates/infrastructure-templates.md) - Terraform and Crossplane compositions
- [CI/CD Templates](./templates/cicd-templates.md) - GitHub Actions workflows

### 🛠️ [Developer Experience](./developer-experience/)
- [CLI Tools](./developer-experience/cli-tools.md) - Platform CLI implementation
- [IDE Integration](./developer-experience/ide-integration.md) - VS Code extensions
- [Developer Onboarding](./developer-experience/onboarding.md) - Automated developer setup

### 🔒 [Security & Compliance](./security/)
- [Policy as Code](./security/policy-as-code.md) - OPA/Gatekeeper policies
- [Compliance Automation](./security/compliance.md) - SOC2, security scanning
- [Secret Management](./security/secrets.md) - Platform secret patterns

### 📊 [Observability](./observability/)
- [Monitoring Setup](./observability/monitoring.md) - Prometheus, Grafana configuration
- [Logging Architecture](./observability/logging.md) - Centralized logging patterns
- [Alerting Strategies](./observability/alerting.md) - Platform alerting best practices

### 🚀 [Implementation Guides](./guides/)
- [Getting Started](./guides/getting-started.md) - Platform bootstrap guide
- [Migration Strategies](./guides/migration.md) - Legacy system migration
- [Scaling Patterns](./guides/scaling.md) - Multi-cluster and multi-region

## Quick Navigation

**Essential Patterns:**
- [Platform API Interface](./architecture/api-patterns.md#platform-resource-api)
- [Golden Path Service Template](./templates/service-templates.md#microservice-template)
- [Environment Provisioning](./architecture/infrastructure.md#environment-provisioning)
- [CLI Tool Structure](./developer-experience/cli-tools.md#platform-cli)

**Implementation Examples:**
- [Complete Service Template](./examples/microservice-template/)
- [Platform API Implementation](./examples/platform-api/)
- [VS Code Extension](./examples/vscode-extension/)
- [GitOps Workflow](./examples/gitops-workflow/)

## Related Documentation

- **Agent Rules**: [/agents/rules/platform/platform-essentials.md](../../agents/rules/platform/platform-essentials.md) - Quick reference patterns
- **Architecture**: [/docs/architecture/](../architecture/) - High-level system design
- **Standards**: [/infrastructure/standards/](../../infrastructure/standards/) - Technical standards

---

**Last Updated:** 2025-08-17  
**Maintainer:** Platform Engineering Team