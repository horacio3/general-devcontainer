# Template Structure Essentials - Quick Reference

Core structural patterns for consistent agent rule organization and documentation architecture.

## Agent Rule Structure

### Essential Pattern (`agents/rules/[component]/essentials.md`)
```markdown
# [Component] Essentials - [Tech] Quick Reference

[2-3 sentence description for AI parsing]

## Core Patterns
### [Pattern Name]
```[language]
// Essential working code template
[copyable implementation]
```

## Configuration
### Environment Variables  
```bash
VAR_NAME=value    # Purpose
```

### Config Files
```[format]
# Essential settings only
```

## Common Tasks
### [Task Name]
```[language]
// Step-by-step implementation
```

## Error Handling
```[language]
// Standard error pattern
```

## Testing
```[language] 
// Basic test template
```

## Quick Links
- [Full Guide](/docs/templates/[component]-guide.md)
- [Templates](/docs/templates/[component]/)
- [Troubleshooting](./troubleshooting.md)
```

### Troubleshooting Pattern (`agents/rules/[component]/troubleshooting.md`)
```markdown
# [Component] Troubleshooting - Quick Fixes

## Common Issues
**[Error]**: Quick fix
**[Another Error]**: Another fix

## Debug Commands
```bash
# Essential debugging commands
```

## Performance Issues
- **[Issue]**: Solution
- **[Another]**: Fix
```

## Documentation Structure

### Comprehensive Guide Pattern (`/docs/templates/[component]-guide.md`)
```markdown
# [Component] Development Guide

> **Quick Reference**: [Essentials](/agents/rules/[component]/essentials.md)

## Overview
[Detailed explanation]

## Setup
[Step-by-step instructions]

## Patterns
[Comprehensive examples]

## Integration
[Cross-component guidance]
```

### Template Collection (`/docs/templates/[component]/`)
- `basic-template.[ext]` - Minimal example
- `advanced-template.[ext]` - Full-featured
- `test-template.[ext]` - Test boilerplate
- `config-template.[ext]` - Configs

## Naming Conventions

### File Naming
- **Agent Rules**: `[component]/essentials.md`, `[component]/troubleshooting.md`
- **Documentation**: `[component]-guide.md`, `[component]-patterns.md`
- **Templates**: `[purpose]-template.[ext]`
- **References**: `[component]-api.md`, `[component]-config.md`

### Directory Structure
```
project/
├── agents/rules/
│   ├── frontend/essentials.md       # <200 lines
│   ├── backend/essentials.md        # <200 lines  
│   └── shared/[pattern].md          # <200 lines
├── docs/
│   ├── templates/
│   │   ├── frontend/                # Full templates
│   │   ├── backend/                 # Complete examples
│   │   └── infrastructure/          # Detailed configs
│   ├── guides/
│   │   ├── frontend-guide.md        # Comprehensive
│   │   └── backend-guide.md         # In-depth
│   └── architecture/
│       └── [component]-design.md    # Detailed design
```

## Cross-Linking Patterns

### From Essentials (Agent Rules)
```markdown
## Quick Links
- [Complete Templates](/docs/templates/[component]/)
- [Development Guide](/docs/guides/[component]-guide.md)
- [Architecture](/docs/architecture/[component]-design.md)
```

### From Documentation
```markdown
> **Quick Reference**: [Essentials](/agents/rules/[component]/essentials.md)
## Templates
[/docs/templates/[component]/](/docs/templates/[component]/): Examples, scaffolding, configs
```

## Tech Stack Adaptations

### React/Frontend
```markdown
# React Essentials - Frontend Quick Reference
## Core Patterns
### Component Structure
```typescript
interface Props { /* minimal */ }
const Component: FC<Props> = () => { /* impl */ };
export default memo(Component);
```
**Full templates**: [/docs/templates/react/](/docs/templates/react/)
```

### Node.js/Backend  
```markdown
# API Essentials - Node.js Quick Reference
## Core Patterns
### Route Handler
```typescript
export const handler = async (req: Request, res: Response) => {
  // validation, logic, response
};
```
**Full templates**: [/docs/templates/nodejs/](/docs/templates/nodejs/)
```

### Infrastructure
```markdown
# Infrastructure Essentials - Terraform Quick Reference
## Core Patterns
### Resource Block
```hcl
resource "aws_instance" "main" {
  # essential config
}
```
**Full modules**: [/docs/templates/terraform/](/docs/templates/terraform/)
```

## Template Organization
### Content Distribution
- **Agent Rules** (≤200 lines): Structure patterns, essential code
- **Templates Directory**: Complete implementations, examples
- **Guide Documentation**: Comprehensive explanations, best practices

### Cross-References
- Agent rules → `/docs/templates/` for complete examples
- Documentation → `agents/rules/` for quick patterns
- Templates → guides and essentials

---

**Key Principles:**
- Agent rules = Quick hits for AI parsing
- Templates = Complete working examples  
- Guides = Comprehensive explanations
- Always cross-link between layers
