---
inclusion: always
---

# Project Structure

## Repository Organization

```
/workspaces/accelerate-upload/
├── ai/                          # AI development standards
│   ├── rules/                   # Quick reference (<200 lines each)
│   └── tasks/                   # Systematic task management
├── docs/                        # Comprehensive documentation
├── frontend/                    # React SPA
├── backend/                     # Node.js Lambda functions
├── infrastructure/              # Terraform/Terragrunt
├── tests/                       # E2E Playwright tests
└── scripts/                     # Deployment and utility scripts
```

## File Organization Standards

**Frontend Structure**
```
frontend/
├── src/
│   ├── components/             # React components
│   │   ├── __tests__/         # Component tests
│   │   └── index.ts           # Barrel exports
│   ├── hooks/                 # Custom React hooks
│   ├── services/              # API integration
│   ├── types/                 # TypeScript definitions
│   └── utils/                 # Utility functions
├── public/                    # Static assets
└── dist/                      # Build output
```

**Backend Structure**
```
backend/
├── src/
│   ├── services/              # Business logic services
│   ├── strategies/            # Strategy pattern implementations
│   │   ├── jwt/              # JWT authentication strategies
│   │   └── storage/          # Storage strategies (S3, local, mock)
│   └── types.ts              # Shared TypeScript types
├── tests/                    # Unit and integration tests
└── dist/                     # Compiled Lambda functions
```

**Infrastructure Structure**
```
infrastructure/
├── modules/                  # Reusable Terraform modules
│   ├── static_site/         # S3 + CloudFront module
│   ├── lambda_api/          # API Gateway + Lambda module
│   └── acm_certificate/     # SSL certificate module
├── environments/            # Environment-specific configs
│   ├── dev/                # Development environment
│   └── prod/               # Production environment
└── standards/              # Infrastructure standards
```

## Naming Conventions

**File Naming**
- **Components**: `PascalCase.tsx` (e.g., `UploadDashboard.tsx`)
- **Hooks**: `camelCase.ts` starting with `use` (e.g., `useAuth.ts`)
- **Services**: `PascalCase.ts` (e.g., `ApiService.ts`)
- **Types**: `camelCase.ts` or `index.ts` for barrel exports
- **Tests**: `*.test.ts` or `*.test.tsx`

**Directory Naming**
- **kebab-case** for multi-word directories
- **camelCase** for single concept directories
- **Consistent** with established patterns

**Variable Naming**
- **camelCase** for variables and functions
- **PascalCase** for components and classes
- **SCREAMING_SNAKE_CASE** for constants
- **Descriptive** names over abbreviations

## Import Patterns

**Import Order (ESLint configured)**
1. Node.js built-ins
2. External packages
3. Internal modules (absolute paths)
4. Relative imports (parent directories first)
5. Type-only imports (with `type` keyword)

**Barrel Exports**
```typescript
// components/index.ts
export { UploadDashboard } from './UploadDashboard';
export { ErrorBoundary } from './ErrorBoundary';
export { LoadingSpinner } from './LoadingSpinner';

// Usage
import { UploadDashboard, ErrorBoundary } from '@/components';
```

## Code Organization Principles

**Single Responsibility**
- One component per file
- One hook per file
- Services grouped by domain

**Dependency Direction**
- Components depend on hooks/services
- Services depend on utilities
- No circular dependencies

**Layered Architecture**
```
Components (UI Layer)
    ↓
Hooks (State Management)
    ↓
Services (Business Logic)
    ↓
Utils (Pure Functions)
```

## Configuration Files

**Root Level Configuration**
- `package.json` - Node.js dependencies and scripts
- `tsconfig.json` - TypeScript configuration
- `eslint.config.js` - ESLint rules
- `CLAUDE.md` - AI development context

**Frontend Configuration**
- `vite.config.ts` - Build configuration
- `tailwind.config.js` - Styling configuration
- `vitest.config.ts` - Test configuration

**Backend Configuration**
- `jest.config.js` - Test configuration
- `tsconfig.json` - TypeScript for Lambda

## Development Workflow Files

**AI Development Standards**
- `/ai/rules/` - Quick reference guides (<200 lines)
- `/docs/` - Comprehensive documentation
- `/.cursor/.cursorrules` - Cursor IDE integration
- `/.kiro/steering/` - Kiro AI context
- `/.github/copilot-instructions.md` - GitHub Copilot guidance

**Task Management**
- `/ai/tasks/active/` - Current work items
- `/ai/tasks/backlog/` - Future improvements
- `/ai/tasks/completed/` - Historical record

## File References for AI Context

**Core Standards** #[[file:ai/rules/shared/coding-standards.md]]
**Frontend Patterns** #[[file:ai/rules/frontend/component-essentials.md]]
**Backend Patterns** #[[file:ai/rules/backend/api-essentials.md]]
**Security Standards** #[[file:ai/rules/security/security-essentials.md]]

## Build and Deploy Structure

**Build Outputs**
- `frontend/dist/` - Static site files
- `backend/dist/` - Lambda function packages
- `infrastructure/` - Terraform state and plans

**Deployment Artifacts**
- Lambda ZIP files in `backend/dist/`
- Static assets in `frontend/dist/`
- Terraform modules in `infrastructure/modules/`