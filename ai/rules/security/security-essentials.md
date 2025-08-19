# Security Essentials - Quick Reference

## Core Security Principles

### Zero Trust Architecture
- Never trust, always verify
- Defense in depth: Multiple security layers
- Least privilege: Minimum necessary permissions
- Fail secure: Default to secure state on failure

### Security by Design
- Security as code: All controls in version control
- Continuous security: Integrated into CI/CD pipelines
- Automated response: Security incidents trigger remediation
- Metrics driven: Security KPIs and dashboards

## Essential Security Patterns

### Authentication (Quick Hits)

**JWT Standards:**
- Algorithm: RS256 (NEVER HS256)
- Expiration: 15 minutes maximum
- Include: issuer, audience, keyid
- Validate: algorithms, issuer, audience, clockTolerance

**OAuth 2.0:**
- REQUIRED: PKCE for public clients
- REQUIRED: state parameter for CSRF
- FORBIDDEN: Implicit flow

**Sessions:**
- secure: true (HTTPS only)
- httpOnly: true (prevent XSS)
- sameSite: 'strict' (CSRF protection)
- maxAge: 900000 (15 minutes)

### Authorization (Quick Hits)

**RBAC Pattern:**
```javascript
function requirePermission(permission) {
  return (req, res, next) => {
    if (!req.user?.permissions?.includes(permission)) {
      return res.status(403).json({ error: 'Access denied' });
    }
    next();
  };
}
```

### Data Protection (Quick Hits)

**Encryption:**
- At rest: AES-256-GCM minimum
- In transit: TLS 1.3 minimum
- Secrets: HashiCorp Vault or AWS Secrets Manager
- PII: Encrypt before storage, redact in logs

**GDPR Essentials:**
- Right to be forgotten: deleteUserData()
- Data portability: exportUserData()
- Consent management: updateConsent()

### Network Security (Quick Hits)

**CORS:**
- Restrictive origin validation
- credentials: true
- Specific methods and headers only

**Security Headers (Required):**
- X-Frame-Options: 'DENY'
- X-Content-Type-Options: 'nosniff'
- Strict-Transport-Security: 'max-age=31536000'
- Content-Security-Policy: restrictive policy

**API Security:**
- Rate limiting: 100 requests/15min default
- Input validation: Joi schemas required
- Output encoding: Always escape user input

### DevSecOps (Quick Hits)

**Required Scans:**
- SAST: ESLint security plugin
- DAST: OWASP ZAP baseline
- Dependencies: npm audit + Snyk
- Infrastructure: tfsec + Trivy

**Quality Gates:**
- Zero critical vulnerabilities
- Zero high vulnerabilities in production
- 80% test coverage minimum
- Security rating: A minimum

### Incident Response (Quick Hits)

**Detection:**
- Structured logging: Winston + JSON format
- Security events: AUTH_FAILED, UNAUTHORIZED_ACCESS, etc.
- Alerting thresholds: 5 failed logins/minute

**Response:**
- Immediate (0-15min): Assess, contain, notify
- Investigation (15min-2h): Scope, root cause, timeline
- Recovery (2-24h): Eradicate, restore, reinforce
- Post-incident (24h+): Document, lessons learned

## Security Checklists

### Pre-Deployment Checklist
- [ ] JWT uses RS256, 15min expiry
- [ ] All PII encrypted and redacted
- [ ] Secrets in vault/secret manager
- [ ] TLS 1.3+ for all connections
- [ ] Security headers implemented
- [ ] Rate limiting configured
- [ ] Input validation on all endpoints
- [ ] SAST/DAST scans passed
- [ ] Zero critical/high vulnerabilities
- [ ] Security logging enabled

### Compliance Essentials
- [ ] SOC2: MFA, access reviews, change management
- [ ] GDPR: Data deletion, export, consent management
- [ ] OWASP Top 10: All vulnerabilities addressed
- [ ] Least privilege IAM policies
- [ ] Audit logging enabled

## AI Tool Security Rules

### ALWAYS Include
- Input validation and sanitization
- Output encoding/escaping
- Authentication and authorization checks
- Security headers
- Rate limiting
- Error handling (no info leakage)
- Security logging

### NEVER Include
- Hardcoded secrets
- SQL injection vulnerabilities
- XSS vulnerabilities
- Weak crypto (MD5, SHA1, DES)
- Debug info in production
- Unvalidated redirects

## Quick Implementation Links

**For complete implementation guides:**
- Authentication: `/docs/security/authentication-guide.md`
- Data Protection: `/docs/security/data-protection-guide.md`
- Network Security: `/docs/security/network-security-guide.md`
- DevSecOps: `/docs/security/devsecops-guide.md`
- Incident Response: `/docs/security/incident-response-guide.md`
- Compliance: `/docs/security/compliance-guide.md`

**Security Standards:**
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- NIST Framework: https://www.nist.gov/cyberframework
- CIS Controls: https://www.cisecurity.org/controls/

---

**Quick Reference Version:** 2.0  
**Last Updated:** 2025-08-17