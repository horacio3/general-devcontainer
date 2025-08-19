# Security Rules & Standards

## Quick Navigation

Secure code generation patterns for AI tools. For comprehensive guides see [📚 /docs/security/](/docs/security/)

### 📁 Files
- `security-essentials.md` - Core patterns & authentication
- `vulnerability-prevention.md` - OWASP Top 10 quick fixes 
- `compliance-frameworks.md` - SOC2, GDPR, HIPAA automation

### 🎯 AI Code Generation Rules

**✅ Always Include:**
- Input validation & sanitization
- Authentication & authorization checks
- Security headers (CORS, CSP, HSTS)
- Generic error handling (no info disclosure)
- Rate limiting & throttling
- Parameterized queries
- Secure session management

**❌ Never Include:**
- Hardcoded secrets/credentials
- SQL injection vulnerabilities
- XSS vulnerabilities
- Weak crypto algorithms
- Debug info in production
- Unvalidated user input

## 🔐 Essential Patterns

### Authentication (JWT RS256)
```javascript
const jwtConfig = {
  algorithm: 'RS256',
  expiresIn: '15m',
  issuer: 'your-service'
};

const sessionConfig = {
  cookie: {
    secure: true,
    httpOnly: true,
    sameSite: 'strict'
  }
};
```

### Input Validation
```javascript
// Validate all inputs
const schema = joi.object({
  email: joi.string().email().required()
});

// Use parameterized queries only
const query = 'SELECT * FROM users WHERE email = ?';
const results = await db.execute(query, [email]);
```

### Security Headers
```javascript
app.use((req, res, next) => {
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('Strict-Transport-Security', 'max-age=31536000');
  res.setHeader('Content-Security-Policy', "default-src 'self'");
  next();
});
```

### Error Handling
```javascript
app.use((error, req, res, next) => {
  logger.error('Error', { error, userId: req.user?.id });
  res.status(500).json({ error: 'Request failed' });
});
```

## 🛡️ OWASP Top 10 Quick Fixes

1. **Broken Access Control** → Verify user owns resource
2. **Crypto Failures** → AES-256-GCM, TLS 1.3+
3. **Injection** → Parameterized queries only
4. **Insecure Design** → Threat modeling required
5. **Misconfiguration** → Secure defaults
6. **Vulnerable Components** → Dependency scanning
7. **Auth Failures** → MFA + account lockout
8. **Integrity Failures** → Supply chain security
9. **Logging Failures** → Audit all actions
10. **SSRF** → URL validation + allowlists

## 📋 Pre-Deployment Checklist
```markdown
- [ ] JWT auth with RS256
- [ ] Input validation on all endpoints
- [ ] Parameterized database queries
- [ ] Security headers configured
- [ ] Rate limiting enabled
- [ ] Secrets in vault (never hardcoded)
- [ ] Generic error responses
- [ ] Audit logging implemented
- [ ] TLS 1.3+ enforced
- [ ] Dependencies scanned
```

## 🚨 Security Testing
```yaml
# Required CI/CD security steps
security-checks:
  - SAST: sonarcloud, semgrep
  - Dependencies: npm audit, snyk
  - Containers: trivy scan
  - Infrastructure: tfsec, checkov
```

## 🔗 Agent Integration
- **DevOps**: Secure pipeline configs → `security-essentials.md`
- **Backend**: API security patterns → `vulnerability-prevention.md` 
- **Database**: Encryption & access → `compliance-frameworks.md`
- **Cloud**: Infrastructure security → `/docs/security/`

## 📚 Detailed Documentation
- [Complete Security Guide](/docs/security/README.md)
- [OWASP Implementation Details](/docs/security/vulnerability-guides/)
- [Compliance Automation](/docs/security/compliance-guide.md)
- [Incident Response](/docs/security/incident-response-guide.md)

---
**Quick reference for AI tools | Detailed guides in /docs/security/**