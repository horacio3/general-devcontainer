# GitHub Copilot Instructions

## Project Context

**Uppy-Powered SPA**: Multi-tenant file upload with JWT magic links and S3 storage

## Centralized Standards → Quick Reference

**All development standards are centralized in `/ai/rules/`**

### Core Standards
- 📝 **Coding Standards**: `/ai/rules/shared/coding-standards.md` - KISS/DRY principles, complexity guidelines
- 📋 **Template Structure**: `/ai/rules/shared/template-structure.md` - File organization patterns

### Backend Development  
- 📋 **API Essentials**: `/ai/rules/backend/api-essentials.md` - Lambda, REST, error handling
- 🔐 **Auth Essentials**: `/ai/rules/backend/auth-essentials.md` - JWT magic links, validation
- 🗃️ **Database**: `/ai/rules/backend/database-essentials.md` - Connection patterns, migrations

### Frontend Development
- ⚛️ **Components**: `/ai/rules/frontend/component-essentials.md` - React, Uppy, TypeScript patterns

### Security & Platform
- 🔒 **Security**: `/ai/rules/security/security-essentials.md` - Authentication, validation, CORS
- 🏗️ **Platform**: `/ai/rules/platform/platform-essentials.md` - AWS, Terraform, deployment

### Comprehensive Documentation
**Detailed guides in `/docs/`** for implementation examples and patterns.

## Technology Stack

### Frontend
- **React 18+** with TypeScript, strict mode, modern hooks
- **Vite** for fast development and optimized builds  
- **Tailwind CSS** utility-first styling with custom theme
- **Uppy** file upload dashboard with AWS S3 plugin

### Backend
- **Node.js** with TypeScript for Lambda-compatible runtime
- **AWS Lambda** serverless functions for API endpoints
- **AWS SDK v3** for S3 operations and service integration
- **JWT** for magic link authentication (1-hour expiry)

### Infrastructure
- **Terraform** Infrastructure as Code with reusable modules
- **Terragrunt** DRY configuration management across environments
- **AWS S3** file storage with CORS and pre-signed URLs
- **CloudFront** CDN for static site distribution

## Code Generation Guidelines

### File Type Restrictions
- **Allowed uploads**: `.sql`, `.cs`, `.java`, `.py` files only
- **Upload path**: `bucket/customerId/*` (customer-scoped)
- **Validation**: Server-side + client-side Uppy restrictions

### Security Requirements
- **JWT tokens**: 1-hour maximum expiry
- **Customer isolation**: Strict S3 path scoping
- **CORS protection**: S3 buckets locked to SPA domain
- **Least privilege**: IAM policies with minimal permissions

### Code Quality Standards
- **KISS principle**: Keep functions under 50 lines, complexity under 10
- **DRY principle**: Extract utilities for repeated logic, centralize configuration
- **Type safety**: Full TypeScript coverage with strict mode
- **Error handling**: Consistent patterns across frontend/backend

### Component Patterns
```typescript
// React components - functional with TypeScript
interface Props {
  // Clear prop definitions
}

export const ComponentName: React.FC<Props> = ({ prop }) => {
  // Custom hooks for state management
  // Early returns for loading/error states
  // Clear JSX structure
};
```

### API Patterns
```typescript
// Lambda functions - async with proper error handling
export const handler = async (event: APIGatewayProxyEvent) => {
  try {
    // Input validation
    // Business logic
    // Consistent response format
  } catch (error) {
    // Proper error logging and response
  }
};
```

### Testing Patterns
- **Unit tests**: Components, hooks, services
- **Integration tests**: API endpoints, file upload flows
- **E2E tests**: Complete user journeys with Playwright

## Development Commands

```bash
# Development
npm run dev          # Start both frontend/backend
npm run test         # Run all test suites  
npm run lint         # ESLint + TypeScript check
npm run typecheck    # TypeScript validation

# Deployment
./deploy.sh          # Full infrastructure deployment
terragrunt plan      # Preview infrastructure changes
terragrunt apply     # Apply infrastructure changes
```

## File Organization

```
/workspaces/accelerate-upload/
├── ai/rules/                    # AI development standards (<200 lines each)
├── docs/                        # Comprehensive documentation  
├── frontend/src/
│   ├── components/             # React components with tests
│   ├── hooks/                  # Custom React hooks
│   ├── services/               # API integration
│   └── utils/                  # Utility functions
├── backend/src/
│   ├── services/               # Business logic services
│   ├── strategies/             # Strategy pattern (JWT, S3)
│   └── types.ts                # Shared TypeScript types
└── infrastructure/modules/      # Reusable Terraform modules
```

## Common Patterns to Suggest

### Uppy Integration
```typescript
// File upload with progress tracking
const uppy = new Uppy({
  restrictions: { 
    allowedFileTypes: ['.sql', '.cs', '.java', '.py'],
    maxNumberOfFiles: null 
  }
})
.use(Dashboard, { inline: true, target: '#dashboard' })
.use(AwsS3, {
  getUploadParameters: (file) => fetchSignedUrl(file.name)
});
```

### JWT Validation
```typescript
// Server-side token verification
const payload = jwt.verify(token, SECRET);
const { customerId, exp } = payload;
if (Date.now() >= exp * 1000) {
  throw new Error('Token expired');
}
```

### Error Boundaries
```typescript
// React error boundary pattern
class ErrorBoundary extends React.Component {
  constructor(props) {
    super(props);
    this.state = { hasError: false };
  }
  
  static getDerivedStateFromError(error) {
    return { hasError: true };
  }
}
```

## Priority Guidelines

1. **Security First** - Follow `/ai/rules/security/` standards for all suggestions
2. **Type Safety** - Ensure full TypeScript coverage
3. **Performance** - Direct S3 uploads, optimized bundles
4. **User Experience** - Clear error messages, loading states
5. **Maintainability** - Follow KISS/DRY principles from coding standards

---

**Always reference `/ai/rules/` for specific development patterns and `/docs/` for detailed implementation guidance.**