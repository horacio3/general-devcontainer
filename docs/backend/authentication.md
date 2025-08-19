# Authentication & Authorization Implementation Guide

Complete implementation patterns and security best practices for backend authentication systems.

## JWT Implementation Patterns

### Complete Token Service Implementation

```typescript
import jwt from 'jsonwebtoken';
import bcrypt from 'bcrypt';
import crypto from 'crypto';

interface TokenPayload {
  userId: string;
  email: string;
  roles: string[];
  permissions: string[];
  sessionId: string;
  tokenType: 'access' | 'refresh';
}

class JWTService {
  private accessTokenSecret: string;
  private refreshTokenSecret: string;
  
  constructor() {
    this.accessTokenSecret = process.env.JWT_ACCESS_SECRET!;
    this.refreshTokenSecret = process.env.JWT_REFRESH_SECRET!;
  }

  generateTokenPair(payload: Omit<TokenPayload, 'tokenType'>) {
    const accessToken = jwt.sign(
      { ...payload, tokenType: 'access' },
      this.accessTokenSecret,
      { expiresIn: '15m' }
    );
    
    const refreshToken = jwt.sign(
      { ...payload, tokenType: 'refresh' },
      this.refreshTokenSecret,
      { expiresIn: '7d' }
    );

    return {
      accessToken,
      refreshToken,
      expiresIn: 900 // 15 minutes
    };
  }

  verifyAccessToken(token: string): TokenPayload {
    return jwt.verify(token, this.accessTokenSecret) as TokenPayload;
  }

  verifyRefreshToken(token: string): TokenPayload {
    return jwt.verify(token, this.refreshTokenSecret) as TokenPayload;
  }
}
```

### Authentication Middleware

```typescript
import { Request, Response, NextFunction } from 'express';

interface AuthenticatedRequest extends Request {
  user?: TokenPayload;
}

export const authenticateToken = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const authHeader = req.headers.authorization;
    const token = authHeader?.split(' ')[1];

    if (!token) {
      return res.status(401).json({ error: 'Access token required' });
    }

    const payload = jwtService.verifyAccessToken(token);
    
    // Verify session is still active
    const session = await sessionService.findById(payload.sessionId);
    if (!session || session.expiresAt < new Date()) {
      return res.status(401).json({ error: 'Session expired' });
    }

    // Update last used timestamp
    await sessionService.updateLastUsed(payload.sessionId);

    req.user = payload;
    next();
  } catch (error) {
    res.status(401).json({ error: 'Invalid or expired token' });
  }
};

export const requireRole = (role: string) => {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!req.user?.roles.includes(role)) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }
    next();
  };
};

export const requirePermission = (permission: string) => {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!req.user?.permissions.includes(permission)) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }
    next();
  };
};
```

### Session Management

```typescript
class SessionService {
  async createSession(userId: string, deviceInfo: any, ipAddress: string) {
    const sessionId = crypto.randomUUID();
    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000); // 7 days

    await db.query(`
      INSERT INTO user_sessions (id, user_id, device_info, ip_address, expires_at)
      VALUES (?, ?, ?, ?, ?)
    `, [sessionId, userId, JSON.stringify(deviceInfo), ipAddress, expiresAt]);

    return sessionId;
  }

  async findById(sessionId: string) {
    const result = await db.query(`
      SELECT * FROM user_sessions WHERE id = ? AND expires_at > NOW()
    `, [sessionId]);
    
    return result[0] || null;
  }

  async updateLastUsed(sessionId: string) {
    await db.query(`
      UPDATE user_sessions SET last_used_at = NOW() WHERE id = ?
    `, [sessionId]);
  }

  async revokeSession(sessionId: string) {
    await db.query(`DELETE FROM user_sessions WHERE id = ?`, [sessionId]);
  }

  async revokeUserSessions(userId: string) {
    await db.query(`DELETE FROM user_sessions WHERE user_id = ?`, [userId]);
  }
}
```

## Multi-Factor Authentication

### TOTP Implementation

```typescript
import * as speakeasy from 'speakeasy';
import * as qrcode from 'qrcode';

class MFAService {
  generateSecret(userId: string, email: string) {
    const secret = speakeasy.generateSecret({
      name: `${process.env.APP_NAME} (${email})`,
      issuer: process.env.APP_NAME,
      length: 32
    });

    return {
      secret: secret.base32,
      qrCodeUrl: secret.otpauth_url
    };
  }

  async generateQRCode(otpauthUrl: string): Promise<string> {
    return qrcode.toDataURL(otpauthUrl);
  }

  verifyToken(secret: string, token: string): boolean {
    return speakeasy.totp.verify({
      secret,
      encoding: 'base32',
      token,
      window: 1 // Allow 1 step variance
    });
  }

  async enableMFA(userId: string, secret: string, token: string) {
    if (!this.verifyToken(secret, token)) {
      throw new Error('Invalid MFA token');
    }

    await db.query(`
      UPDATE users SET mfa_enabled = true, mfa_secret = ? WHERE id = ?
    `, [secret, userId]);
  }

  async verifyMFAToken(userId: string, token: string): Promise<boolean> {
    const user = await db.query(`
      SELECT mfa_secret FROM users WHERE id = ? AND mfa_enabled = true
    `, [userId]);

    if (!user[0]) return false;

    return this.verifyToken(user[0].mfa_secret, token);
  }
}
```

### SMS MFA Implementation

```typescript
import { SNS } from 'aws-sdk';

class SMSMFAService {
  private sns = new SNS();

  async sendVerificationCode(phoneNumber: string): Promise<string> {
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const message = `Your verification code is: ${code}`;

    await this.sns.publish({
      PhoneNumber: phoneNumber,
      Message: message
    }).promise();

    // Store code in Redis with expiration
    await redis.setex(`sms_code:${phoneNumber}`, 300, code); // 5 minutes

    return code;
  }

  async verifyCode(phoneNumber: string, code: string): Promise<boolean> {
    const storedCode = await redis.get(`sms_code:${phoneNumber}`);
    
    if (storedCode === code) {
      await redis.del(`sms_code:${phoneNumber}`);
      return true;
    }

    return false;
  }
}
```

## OAuth 2.0 Integration

### Google OAuth Implementation

```typescript
import { OAuth2Client } from 'google-auth-library';

class GoogleOAuthService {
  private client: OAuth2Client;

  constructor() {
    this.client = new OAuth2Client(
      process.env.GOOGLE_CLIENT_ID,
      process.env.GOOGLE_CLIENT_SECRET,
      process.env.GOOGLE_REDIRECT_URI
    );
  }

  getAuthUrl(): string {
    return this.client.generateAuthUrl({
      access_type: 'offline',
      scope: ['profile', 'email']
    });
  }

  async exchangeCodeForTokens(code: string) {
    const { tokens } = await this.client.getToken(code);
    this.client.setCredentials(tokens);
    return tokens;
  }

  async getUserInfo(accessToken: string) {
    const ticket = await this.client.verifyIdToken({
      idToken: accessToken,
      audience: process.env.GOOGLE_CLIENT_ID
    });

    const payload = ticket.getPayload();
    return {
      id: payload?.sub,
      email: payload?.email,
      name: payload?.name,
      picture: payload?.picture
    };
  }
}
```

### GitHub OAuth Implementation

```typescript
class GitHubOAuthService {
  async exchangeCodeForToken(code: string): Promise<string> {
    const response = await fetch('https://github.com/login/oauth/access_token', {
      method: 'POST',
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        client_id: process.env.GITHUB_CLIENT_ID,
        client_secret: process.env.GITHUB_CLIENT_SECRET,
        code
      })
    });

    const data = await response.json();
    return data.access_token;
  }

  async getUserInfo(accessToken: string) {
    const response = await fetch('https://api.github.com/user', {
      headers: {
        'Authorization': `token ${accessToken}`
      }
    });

    return response.json();
  }
}
```

## Advanced Security Patterns

### Rate Limiting Implementation

```typescript
import rateLimit from 'express-rate-limit';
import RedisStore from 'rate-limit-redis';
import Redis from 'ioredis';

const redis = new Redis(process.env.REDIS_URL);

// Login rate limiting
export const loginLimiter = rateLimit({
  store: new RedisStore({
    client: redis,
    prefix: 'login:'
  }),
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 5, // 5 attempts per window
  message: 'Too many login attempts, please try again later',
  standardHeaders: true,
  legacyHeaders: false
});

// General API rate limiting
export const apiLimiter = rateLimit({
  store: new RedisStore({
    client: redis,
    prefix: 'api:'
  }),
  windowMs: 60 * 1000, // 1 minute
  max: 100, // 100 requests per minute
  message: 'API rate limit exceeded'
});
```

### CSRF Protection

```typescript
import csrf from 'csurf';

export const csrfProtection = csrf({
  cookie: {
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    sameSite: 'strict'
  }
});

// Endpoint to get CSRF token
app.get('/csrf-token', csrfProtection, (req, res) => {
  res.json({ csrfToken: req.csrfToken() });
});
```

### Password Security

```typescript
import bcrypt from 'bcrypt';
import zxcvbn from 'zxcvbn';

class PasswordService {
  private readonly saltRounds = 12;

  async hashPassword(password: string): Promise<string> {
    return bcrypt.hash(password, this.saltRounds);
  }

  async verifyPassword(password: string, hash: string): Promise<boolean> {
    return bcrypt.compare(password, hash);
  }

  validatePasswordStrength(password: string): { isValid: boolean; score: number; feedback: string[] } {
    const result = zxcvbn(password);
    
    return {
      isValid: result.score >= 3,
      score: result.score,
      feedback: result.feedback.suggestions
    };
  }

  generateSecurePassword(length: number = 16): string {
    const charset = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*';
    let password = '';
    
    for (let i = 0; i < length; i++) {
      password += charset.charAt(Math.floor(Math.random() * charset.length));
    }
    
    return password;
  }
}
```

## Database Schema Extensions

### Complete Authentication Schema

```sql
-- Enhanced users table with security features
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NULL,
    email_verified_at TIMESTAMP NULL,
    phone_verified_at TIMESTAMP NULL,
    
    -- MFA configuration
    mfa_enabled BOOLEAN DEFAULT FALSE,
    mfa_secret VARCHAR(255) NULL,
    backup_codes JSON NULL,
    
    -- Security tracking
    failed_login_attempts INT DEFAULT 0,
    locked_until TIMESTAMP NULL,
    last_login_at TIMESTAMP NULL,
    last_login_ip VARCHAR(45) NULL,
    
    -- OAuth providers
    google_id VARCHAR(255) NULL UNIQUE,
    github_id VARCHAR(255) NULL UNIQUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_users_email (email),
    INDEX idx_users_google_id (google_id),
    INDEX idx_users_github_id (github_id)
);

-- Enhanced sessions with device tracking
CREATE TABLE user_sessions (
    id VARCHAR(255) PRIMARY KEY,
    user_id BIGINT NOT NULL,
    refresh_token_hash VARCHAR(255) NOT NULL,
    
    -- Device information
    device_info JSON,
    user_agent TEXT,
    ip_address VARCHAR(45),
    location JSON NULL,
    
    -- Session lifecycle
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_used_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    revoked_at TIMESTAMP NULL,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_sessions_user_id (user_id),
    INDEX idx_sessions_expires_at (expires_at),
    INDEX idx_sessions_refresh_token (refresh_token_hash)
);

-- Login attempt tracking
CREATE TABLE login_attempts (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    user_agent TEXT,
    success BOOLEAN NOT NULL,
    failure_reason VARCHAR(100) NULL,
    attempted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_login_attempts_email (email),
    INDEX idx_login_attempts_ip (ip_address),
    INDEX idx_login_attempts_attempted_at (attempted_at)
);

-- Password reset tokens
CREATE TABLE password_reset_tokens (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    token_hash VARCHAR(255) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_password_reset_token (token_hash),
    INDEX idx_password_reset_expires (expires_at)
);

-- Role-based access control
CREATE TABLE roles (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE permissions (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    resource VARCHAR(100) NOT NULL,
    action VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY unique_permission (resource, action)
);

CREATE TABLE role_permissions (
    role_id BIGINT NOT NULL,
    permission_id BIGINT NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE
);

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_by BIGINT NULL,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_by) REFERENCES users(id) ON DELETE SET NULL
);
```

## Security Testing Patterns

### Authentication Test Suite

```typescript
import request from 'supertest';
import app from '../app';

describe('Authentication', () => {
  describe('POST /auth/login', () => {
    it('should authenticate valid credentials', async () => {
      const response = await request(app)
        .post('/auth/login')
        .send({
          email: 'user@example.com',
          password: 'validpassword'
        })
        .expect(200);

      expect(response.body).toHaveProperty('accessToken');
      expect(response.body).toHaveProperty('refreshToken');
    });

    it('should reject invalid credentials', async () => {
      const response = await request(app)
        .post('/auth/login')
        .send({
          email: 'user@example.com',
          password: 'wrongpassword'
        })
        .expect(401);

      expect(response.body.error).toBe('Invalid credentials');
    });

    it('should implement rate limiting', async () => {
      // Make 6 failed attempts (limit is 5)
      for (let i = 0; i < 6; i++) {
        await request(app)
          .post('/auth/login')
          .send({
            email: 'user@example.com',
            password: 'wrongpassword'
          });
      }

      const response = await request(app)
        .post('/auth/login')
        .send({
          email: 'user@example.com',
          password: 'wrongpassword'
        })
        .expect(429);

      expect(response.body.error).toMatch(/too many/i);
    });
  });

  describe('JWT Token Security', () => {
    it('should reject tampered tokens', async () => {
      const tamperedToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiIxMjMiLCJpYXQiOjE2MzI0NzQ4MDB9.invalid';
      
      const response = await request(app)
        .get('/api/protected')
        .set('Authorization', `Bearer ${tamperedToken}`)
        .expect(401);

      expect(response.body.error).toBe('Invalid or expired token');
    });

    it('should reject expired tokens', async () => {
      // Create an expired token
      const expiredToken = jwt.sign(
        { userId: '123' },
        process.env.JWT_ACCESS_SECRET!,
        { expiresIn: '-1m' }
      );

      const response = await request(app)
        .get('/api/protected')
        .set('Authorization', `Bearer ${expiredToken}`)
        .expect(401);

      expect(response.body.error).toBe('Invalid or expired token');
    });
  });
});
```

## Compliance & Audit Logging

### Audit Log Implementation

```typescript
class AuditLogger {
  async log(event: {
    userId?: string;
    action: string;
    resource?: string;
    metadata?: any;
    ipAddress?: string;
    userAgent?: string;
  }) {
    await db.query(`
      INSERT INTO audit_logs (user_id, action, resource, metadata, ip_address, user_agent)
      VALUES (?, ?, ?, ?, ?, ?)
    `, [
      event.userId || null,
      event.action,
      event.resource || null,
      JSON.stringify(event.metadata || {}),
      event.ipAddress || null,
      event.userAgent || null
    ]);
  }

  async logLogin(userId: string, success: boolean, ipAddress: string, userAgent: string) {
    await this.log({
      userId,
      action: success ? 'LOGIN_SUCCESS' : 'LOGIN_FAILED',
      resource: 'authentication',
      ipAddress,
      userAgent
    });
  }

  async logLogout(userId: string, ipAddress: string) {
    await this.log({
      userId,
      action: 'LOGOUT',
      resource: 'authentication',
      ipAddress
    });
  }

  async logPermissionCheck(userId: string, permission: string, granted: boolean) {
    await this.log({
      userId,
      action: 'PERMISSION_CHECK',
      resource: 'authorization',
      metadata: { permission, granted }
    });
  }
}
```

## Production Deployment Checklist

### Security Configuration

- [ ] HTTPS enforced with strong TLS configuration
- [ ] JWT secrets are cryptographically secure (>256 bits)
- [ ] Environment variables secured and not logged
- [ ] Database connections encrypted
- [ ] Rate limiting configured appropriately
- [ ] CORS policies restrictive to required origins
- [ ] Security headers implemented (HSTS, CSP, etc.)
- [ ] Input validation on all authentication endpoints
- [ ] Password policies enforce complexity requirements
- [ ] Account lockout policies prevent brute force
- [ ] Session timeout configured appropriately
- [ ] MFA enforced for privileged accounts
- [ ] Audit logging captures all security events
- [ ] Regular security dependency updates scheduled
- [ ] Penetration testing completed
- [ ] Compliance requirements met (GDPR, SOC2, etc.)

This comprehensive guide provides the detailed implementation patterns that support the essential auth rules in `/agents/rules/backend/auth-essentials.md`.