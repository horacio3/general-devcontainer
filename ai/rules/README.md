# Agent Rules - Quick Hits

Essential development patterns following Zach Davis's approach from LaunchDarkly. **These are "quick hits" - essential patterns only, kept under 200 lines for optimal AI parsing.**

## Structure

### 🎯 Agent Rules (This Directory)
**Purpose**: Quick reference patterns for AI agents  
**Format**: Essential patterns, checklists, and quick references  
**Length**: Keep under 200 lines per file  
**Content**: What to do, not how to do it  

### 📚 Complete Documentation  
**Location**: `/docs/` directory  
**Purpose**: Comprehensive implementation guides and code examples  
**Format**: Detailed tutorials, complete code samples, and deep-dive explanations  
**Content**: How to implement the patterns from agent rules  

## Quick Navigation

### Backend Development
- [API Essentials](./backend/api-essentials.md) → [Full API Patterns](/docs/backend/api-patterns.md)
- [Database Integration](./backend/database-integration.md) → [Full DB Patterns](/docs/backend/database-patterns.md)
- [Auth Essentials](./backend/auth-essentials.md) → [Full Auth Patterns](/docs/backend/auth-patterns.md)

### Platform Engineering  
- [Platform Essentials](./platform/platform-essentials.md) → [Full Platform Docs](/docs/platform/)

### Database Management
- [Migration Management](./database/migration-management.md) → [Full Migration Docs](/docs/database/migration-patterns.md)

### Security
- [Security Essentials](./security/security-essentials.md) → [Full Security Docs](/docs/security/)

### Frontend Development
- [Component Essentials](./frontend/component-essentials.md) → [Full Frontend Docs](/docs/frontend/)

## File Standards

### Agent Rules Format
```markdown
# Title - Quick Hits

Brief description. **For complete implementation, see [/docs/area/](/docs/area/).**

## Essential Pattern 1
- Bullet point essentials
- Key requirements only

## Essential Pattern 2  
- Core concepts
- Must-have implementations

## Implementation Checklist
- [ ] Essential item 1
- [ ] Essential item 2

## Quick Reference
**Common commands/patterns in brief**

**For complete details, see [Full Documentation](/docs/area/).**

---
**Next Review:** YYYY-MM-DD | **Keep Under:** 200 lines
```

### Documentation Format (in /docs/)
- Complete implementation examples
- Detailed code samples
- Step-by-step tutorials
- Advanced patterns and edge cases
- Framework-specific implementations

## Recent Changes

**2025-08-17**: Implemented Zach Davis's actual approach
- Streamlined top 5 longest files from 1,755+ lines to <300 lines each
- Moved detailed code examples to `/docs/` directory
- Added proper cross-linking between rules and comprehensive docs
- Maintained all essential patterns while improving AI parseability

## Usage Guidelines

### For AI Agents
1. **Start with agent rules**: Get essential patterns and requirements
2. **Reference comprehensive docs**: When implementation details needed
3. **Follow checklists**: Ensure complete implementation
4. **Use quick references**: For common patterns and commands

### For Developers
1. **Agent rules**: Quick refresher on essential patterns
2. **Full documentation**: Complete implementation guidance
3. **Cross-references**: Navigate between overview and details
4. **Implementation checklists**: Verify completeness

---

**Principle**: Keep agent rules concise and actionable. Detailed examples belong in `/docs/`.