---
inclusion: always
---

# Technology Stack

## Core Technologies

**Frontend Stack**
- **React 18+** with TypeScript - Modern hooks, Suspense, strict mode
- **Vite** - Fast development and optimized builds
- **Tailwind CSS** - Utility-first styling with custom theme
- **Uppy** - File upload dashboard with AWS S3 plugin

**Backend Stack**
- **Node.js** with TypeScript - Lambda-compatible runtime
- **AWS Lambda** - Serverless functions for API endpoints
- **AWS SDK v3** - S3 operations and AWS service integration
- **JWT** - Magic link authentication with 1-hour expiry

**Infrastructure**
- **Terraform** - Infrastructure as Code with modules
- **Terragrunt** - DRY configuration management
- **AWS S3** - File storage with CORS and pre-signed URLs
- **CloudFront** - CDN for static site distribution
- **API Gateway** - REST API with CORS support

## Development Tools

**Code Quality**
- **ESLint** - Code linting with TypeScript support
- **Prettier** - Code formatting (integrated with ESLint)
- **TypeScript** - Strict mode with full type coverage

**Testing**
- **Vitest** - Unit testing framework
- **Playwright** - E2E testing with multi-browser support
- **Jest** - Backend unit testing

## Architectural Constraints

**Security Requirements**
- JWT tokens expire in 1 hour maximum
- Customer-scoped S3 uploads: `bucket/customerId/*`
- CORS protection on all buckets
- Least-privilege IAM policies

**File Restrictions**
- Allowed extensions: `.sql`, `.cs`, `.java`, `.py`
- Server-side validation required
- Client-side Uppy restrictions as backup

**Performance Standards**
- Bundle size < 500KB (excluding Uppy)
- Lambda cold start < 2s
- File upload direct to S3 (no Lambda proxy)

## Development Standards Reference

**All coding standards centralized in `/ai/rules/`:**

- `/ai/rules/shared/coding-standards.md` - KISS/DRY principles
- `/ai/rules/frontend/component-essentials.md` - React patterns
- `/ai/rules/backend/api-essentials.md` - Lambda/API patterns
- `/ai/rules/security/security-essentials.md` - Security requirements

## Preferred Libraries

**Frontend Dependencies**
```json
{
  "@uppy/core": "^3.0.0",
  "@uppy/dashboard": "^3.0.0", 
  "@uppy/aws-s3": "^3.0.0",
  "react": "^18.0.0",
  "tailwindcss": "^3.0.0"
}
```

**Backend Dependencies**
```json
{
  "@aws-sdk/client-s3": "^3.0.0",
  "@aws-sdk/s3-request-presigner": "^3.0.0",
  "jsonwebtoken": "^9.0.0",
  "@types/jsonwebtoken": "^9.0.0"
}
```

## Command Standards

**Development Commands**
- `npm run dev` - Start both frontend/backend locally
- `npm run test` - Run all test suites
- `npm run lint` - ESLint + TypeScript check
- `npm run build` - Production build

**Deployment Commands**
- `./deploy.sh` - Full infrastructure deployment
- `terragrunt plan` - Preview infrastructure changes
- `terragrunt apply` - Apply infrastructure changes