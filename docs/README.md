# Documentation Framework

A dual-purpose documentation system that serves both human developers and AI tools, supporting any technology stack with detailed guides and quick-reference patterns.

## Structure Overview

```
/docs/                    # Developer documentation
├── architecture/         # System design and technical decisions
├── guides/              # Step-by-step tutorials and workflows
├── reference/           # API documentation and specifications
├── operations/          # Deployment, monitoring, and maintenance
└── contributing/        # Development standards and workflows

/ai/rules/               # AI-friendly quick reference patterns
├── [component]/         # Component-specific patterns
│   ├── essentials.md    # Core patterns and templates
│   └── troubleshooting.md # Common issues and solutions
└── shared/             # Cross-cutting standards and patterns
```

## Documentation Strategy

**Dual-Purpose Design:**
- **Quick Reference** (`/ai/rules/`) - AI-friendly patterns and templates
- **Detailed Guides** (`/docs/`) - Full explanations and context
- **Bidirectional Links** - Navigation between quick and detailed content

## Technology Support

Supports any development stack:
- **Frontend Frameworks** - React, Vue, Angular, Svelte, vanilla JavaScript
- **Backend Languages** - Node.js, Python, Go, Java, .NET, PHP, Ruby
- **Infrastructure Tools** - Terraform, CloudFormation, Kubernetes, Docker
- **Mobile Platforms** - React Native, Flutter, native iOS/Android
- **Data & ML** - Analytics pipelines, machine learning workflows, ETL processes

## Core Principles

1. **Single Source of Truth** - Each concept documented once, referenced everywhere
2. **Living Documentation** - Automated updates from code changes
3. **Continuous Validation** - Links, examples, and references verified in CI/CD
4. **Community Contributions** - Low-friction contribution process for all team members

## Usage Guide

### AI Development Tools
- **Start with** `/ai/rules/[component]/essentials.md` for immediate patterns
- **Apply templates** directly from quick reference files
- **Reference comprehensive docs** via cross-links when needed

### Developer Workflow
- **Learning** - Begin with `/docs/guides/` for step-by-step tutorials
- **Reference** - Use `/docs/reference/` for detailed specifications
- **Contributing** - Add new patterns to `/ai/rules/` from working code

### Team Leadership
- **Architecture** - Design decisions in `/docs/architecture/`
- **Operations** - Deployment procedures in `/docs/operations/`
- **Standards** - Team guidelines in `/docs/contributing/`

## Getting Started

### Setup Checklist
- [ ] Create component directories in `/ai/rules/`
- [ ] Establish `/docs/` structure for comprehensive guides
- [ ] Implement bidirectional cross-linking
- [ ] Configure automated link validation
- [ ] Create contribution templates and workflows
- [ ] Set up code-to-docs update triggers
- [ ] Enable search across documentation types
- [ ] Configure usage analytics and metrics

## Success Metrics

### Target Improvements
- **Onboarding Time** - Reduce new developer ramp-up time
- **Support Questions** - Decrease "how-to" questions
- **AI Tool Performance** - Improve code generation accuracy and speed
- **Documentation Currency** - Keep docs updated with code changes
- **Knowledge Sharing** - Better collaboration across teams and projects

## Next Steps

1. **Setup** - Follow the [Framework Setup Guide](./guides/framework-setup.md)
2. **Patterns** - Review [Component Patterns](../ai/rules/README.md)
3. **Maintenance** - Configure [Documentation Procedures](./operations/documentation-maintenance.md)
