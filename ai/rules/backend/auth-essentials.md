# Authentication & Authorization - Quick Hits

Essential security patterns for secure authentication across all backend technologies.

**📚 Complete Implementation Guide:** [/docs/backend/authentication.md](/docs/backend/authentication.md)

## Core JWT Patterns

### Token Structure
```typescript
interface TokenPayload {
  userId: string;
  email: string;
  roles: string[];
  permissions: string[];
  sessionId: string;
  tokenType: 'access' | 'refresh';
}
```

### Essential Token Flow
```typescript
// 1. Login → Generate tokens
const tokens = jwtService.generateTokenPair(userPayload);
// 2. Request → Verify access token
const user = jwtService.verifyAccessToken(token);
// 3. Refresh → Generate new access token
const newToken = jwtService.refreshAccessToken(refreshToken);
```

## Security Requirements

### Authentication Flow
1. **Login**: Validate credentials → Generate token pair → Create session
2. **Request**: Extract token → Verify signature → Check session validity
3. **Refresh**: Validate refresh token → Generate new access token
4. **Logout**: Revoke session → Invalidate tokens

### Authorization Patterns
- **RBAC**: Role-based access control
- **PBAC**: Permission-based access control  
- **Ownership**: Resource ownership validation
- **Context**: IP/device/time-based access control

### Session Security
- Store sessions in Redis/database with expiry
- Support multi-device concurrent sessions
- Implement session revocation capabilities
- Track session activity and anomalies

## Security Standards

### Token Lifecycle
- **Access tokens**: 15-minute expiry
- **Refresh tokens**: 7-day expiry with rotation
- **Storage**: httpOnly cookies for refresh tokens
- **Validation**: Signature + expiry + session checks

### Password Standards
- **Hashing**: bcrypt/scrypt/Argon2 (12+ rounds)
- **Policy**: 8+ chars, complexity requirements
- **Rate limiting**: 5 attempts per 15 minutes
- **Reset**: Secure token-based password recovery

### API Security
- **Transport**: HTTPS only with HSTS headers
- **CSRF**: Token-based protection for state changes
- **Rate limits**: Tiered by authentication status
- **Validation**: Strict input sanitization

## MFA & OAuth

### MFA Methods
- **TOTP**: Google Authenticator, Authy
- **SMS/Email**: Verification codes
- **Hardware**: FIDO2/WebAuthn keys

### OAuth Providers
- **Google/GitHub/Microsoft**: Standard OAuth 2.0
- **Auth0/Cognito**: Managed services

### Implementation Pattern
```typescript
// OAuth flow: redirect → callback → exchange code → get user info
res.redirect(oauth.getAuthUrl());
const tokens = await oauth.exchangeCode(code);
const user = await oauth.getUserInfo(tokens.access_token);
```

## Essential Middleware

### Auth Middleware Pattern
```typescript
// Base authentication
app.use('/api', authenticateToken);

// Role-based authorization
app.use('/api/admin', requireRole('admin'));

// Resource ownership
app.get('/api/users/:id', requireOwnership, handler);

// Permission-based
app.use('/api/reports', requirePermission('reports:read'));
```

### Security & Permissions
```typescript
// Security headers
app.use(helmet({ hsts: { maxAge: 31536000 } }));

// Permission helpers
const hasRole = (user, role) => user.roles.includes(role);
const hasPermission = (user, perm) => user.permissions.includes(perm);
const ownsResource = (user, resource) => resource.ownerId === user.id;
```

## Database Schema

**Core Tables:** users, user_sessions, roles, user_roles
**📚 Complete schema:** [/docs/backend/authentication.md#database-schema-extensions](/docs/backend/authentication.md#database-schema-extensions)

## Security Testing

**Auth Tests:** Valid/invalid login, token handling, rate limiting
**AuthZ Tests:** RBAC, permissions, ownership, privilege escalation  
**Security Tests:** SQL injection, JWT tampering, CSRF, input validation

**📚 Complete test suite:** [/docs/backend/authentication.md#security-testing-patterns](/docs/backend/authentication.md#security-testing-patterns)

## Implementation Checklist

**Core Security:** JWT (256+ bit), bcrypt/Argon2, Redis sessions, HTTPS, rate limiting
**Authorization:** RBAC, permissions, ownership, middleware protection  
**Production:** MFA, OAuth, audit logging, token rotation, monitoring

## Quick Reference

### Auth Endpoints
```bash
POST /auth/login    { email, password } → { accessToken, refreshToken }
POST /auth/refresh  { refreshToken } → { accessToken }
POST /auth/logout   { refreshToken } → { success }
```

### Middleware Examples
```typescript
app.use('/api', authenticateToken);                    // Base auth
app.use('/api/admin', requireRole('admin'));           // Role check  
app.get('/users/:id', requireOwnership, handler);      // Ownership
```

### Security Rules
- **Tokens**: 15min access, 7day refresh, rotation required
- **Passwords**: bcrypt 12+ rounds, complexity policy
- **Sessions**: Redis/DB storage, expiry tracking
- **Rate limits**: 5 login attempts per 15 minutes
- **Headers**: HSTS, CSP, X-Frame-Options, CSRF tokens

**📚 Complete implementations:** [/docs/backend/authentication.md](/docs/backend/authentication.md)

---
**Next Review:** 2025-11-17 | **Lines:** <200