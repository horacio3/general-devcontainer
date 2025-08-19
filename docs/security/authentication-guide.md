# Authentication Implementation Guide

## JWT Implementation Standards

### Secure JWT Configuration
```javascript
// REQUIRED: Secure JWT configuration
const jwtConfig = {
  algorithm: 'RS256',          // NEVER use HS256 in production
  expiresIn: '15m',           // Short-lived tokens
  issuer: 'your-service',
  audience: 'your-app',
  keyid: process.env.JWT_KEY_ID
};

// REQUIRED: Token validation
function validateToken(token) {
  try {
    return jwt.verify(token, publicKey, {
      algorithms: ['RS256'],
      issuer: 'your-service',
      audience: 'your-app',
      clockTolerance: 30
    });
  } catch (error) {
    throw new UnauthorizedError('Invalid token');
  }
}
```

### OAuth 2.0 / OpenID Connect
- REQUIRED: PKCE for public clients
- REQUIRED: state parameter for CSRF protection
- REQUIRED: Secure redirect URI validation
- FORBIDDEN: Implicit flow (use Authorization Code + PKCE)

### Session Management
```javascript
// REQUIRED: Secure session configuration
app.use(session({
  name: 'sessionId',
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  rolling: true,
  cookie: {
    secure: true,        // HTTPS only
    httpOnly: true,      // Prevent XSS
    maxAge: 900000,      // 15 minutes
    sameSite: 'strict'   // CSRF protection
  },
  store: new RedisStore({
    host: process.env.REDIS_HOST,
    port: process.env.REDIS_PORT,
    password: process.env.REDIS_PASSWORD
  })
}));
```

## Authorization Patterns

### Role-Based Access Control (RBAC)
```javascript
// REQUIRED: Permission checking middleware
function requirePermission(permission) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    
    if (!req.user.permissions.includes(permission)) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }
    
    next();
  };
}

// Usage example
app.get('/admin/users', requirePermission('users:read'), getUsersHandler);
```

### Attribute-Based Access Control (ABAC)
```javascript
// REQUIRED: Context-aware authorization
function authorize(resource, action, context) {
  return (req, res, next) => {
    const decision = policyEngine.evaluate({
      subject: req.user,
      resource: resource,
      action: action,
      environment: context
    });
    
    if (decision !== 'PERMIT') {
      return res.status(403).json({ error: 'Access denied' });
    }
    
    next();
  };
}
```