# Kiro AI Project Context

**Project**: Uppy-Powered SPA - Multi-tenant file upload with JWT magic links

## Quick Reference → Centralized Standards

**All development standards are centralized in `/ai/rules/`**

- 📋 **Backend API**: `/ai/rules/backend/api-essentials.md`
- 🔐 **Authentication**: `/ai/rules/backend/auth-essentials.md`  
- 🗃️ **Database**: `/ai/rules/backend/database-essentials.md`
- ⚛️ **Frontend**: `/ai/rules/frontend/component-essentials.md`
- 🔒 **Security**: `/ai/rules/security/security-essentials.md`
- 🏗️ **Platform**: `/ai/rules/platform/platform-essentials.md`
- 📝 **Coding Standards**: `/ai/rules/shared/coding-standards.md`

**Comprehensive documentation in `/docs/`** for detailed implementation guides.

## Architecture Overview

- **Frontend**: React SPA with Uppy dashboard + Tailwind CSS
- **Backend**: Node.js Lambda functions (JWT auth + S3 signing)
- **Infrastructure**: Terraform/Terragrunt for AWS resources
- **Security**: JWT magic links (1hr expiry) + customer-scoped uploads

## Key Technologies

- **Languages**: TypeScript, Node.js
- **Frontend**: React, Uppy, Tailwind CSS
- **Backend**: AWS Lambda, JWT, AWS SDK v3
- **Infrastructure**: Terraform, AWS (S3, CloudFront, API Gateway)
- **CI/CD**: GitHub Actions with OIDC

## File Restrictions

- **Allowed**: `.sql`, `.cs`, `.java`, `.py` files only
- **Upload Path**: `bucket/customerId/*` (customer-scoped)
- **Validation**: Server-side filename + client-side Uppy restrictions

## Development Priorities

1. **Security First**: Follow `/ai/rules/security/` standards
2. **KISS/DRY**: Keep code simple, avoid duplication
3. **Type Safety**: Full TypeScript coverage
4. **Testing**: Unit + integration + E2E coverage

## Quick Commands

```bash
# Development
npm run dev          # Start both frontend/backend
npm run test         # Run all tests
npm run lint         # Check code standards
npm run typecheck    # TypeScript validation

# Deployment
./deploy.sh          # Full infrastructure deployment
npm run build        # Build frontend for production
```

## Common Tasks

- **API Changes**: Update `backend/openapi.yaml` + implement
- **UI Components**: Follow React patterns in `/ai/rules/frontend/`
- **Database**: Use patterns from `/ai/rules/backend/database-essentials.md`
- **Security**: Apply `/ai/rules/security/` for all changes

## Active Standards

✅ **Follow centralized `/ai/rules/` for all development decisions**  
✅ **Check `/docs/` for detailed implementation guidance**  
✅ **Maintain security-first approach for all changes**  
✅ **Keep responses under 200 lines (Zach Davis pattern)**

---

*For detailed guidance, always reference the centralized standards in `/ai/rules/` directory.*