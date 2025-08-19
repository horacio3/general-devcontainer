# Data Protection Implementation Guide

## Encryption Standards

### Data at Rest
```javascript
// REQUIRED: AES-256-GCM for application-level encryption
const crypto = require('crypto');

function encrypt(plaintext, key) {
  const iv = crypto.randomBytes(16);
  const cipher = crypto.createCipher('aes-256-gcm', key);
  cipher.setAAD(Buffer.from('additional-data'));
  
  let encrypted = cipher.update(plaintext, 'utf8', 'hex');
  encrypted += cipher.final('hex');
  
  const authTag = cipher.getAuthTag();
  
  return {
    encrypted,
    iv: iv.toString('hex'),
    authTag: authTag.toString('hex')
  };
}
```

### Data in Transit
- REQUIRED: TLS 1.3 minimum
- REQUIRED: Perfect Forward Secrecy
- REQUIRED: Certificate pinning for mobile apps
- FORBIDDEN: Self-signed certificates in production

## Secrets Management

### Vault Integration Pattern
```javascript
// REQUIRED: HashiCorp Vault integration
const vault = require('node-vault')({
  apiVersion: 'v1',
  endpoint: process.env.VAULT_ADDR,
  token: process.env.VAULT_TOKEN
});

async function getSecret(path) {
  try {
    const response = await vault.read(path);
    return response.data.data;
  } catch (error) {
    throw new Error(`Failed to retrieve secret: ${error.message}`);
  }
}

// REQUIRED: Secret rotation
async function rotateSecret(path, newValue) {
  await vault.write(path, { data: newValue });
  // Notify applications of rotation
  await notifySecretRotation(path);
}
```

### Environment Variable Security
```bash
# REQUIRED: Secure environment variable patterns
export DB_PASSWORD_FILE=/run/secrets/db_password
export API_KEY_FILE=/run/secrets/api_key

# FORBIDDEN: Plain text secrets in environment
# export DB_PASSWORD=plaintext_password  # NEVER DO THIS
```

## PII Handling

### Data Classification
```javascript
// REQUIRED: PII classification and handling
const PII_FIELDS = [
  'email', 'phone', 'ssn', 'address', 'name',
  'credit_card', 'passport', 'license'
];

function sanitizeForLogging(data) {
  const sanitized = { ...data };
  
  PII_FIELDS.forEach(field => {
    if (sanitized[field]) {
      sanitized[field] = '[REDACTED]';
    }
  });
  
  return sanitized;
}

// REQUIRED: PII encryption before storage
function encryptPII(data) {
  const encrypted = {};
  
  Object.keys(data).forEach(key => {
    if (PII_FIELDS.includes(key)) {
      encrypted[key] = encrypt(data[key], process.env.PII_ENCRYPTION_KEY);
    } else {
      encrypted[key] = data[key];
    }
  });
  
  return encrypted;
}
```

## GDPR Compliance

### Data Protection by Design
```javascript
// REQUIRED: GDPR compliance patterns
const gdprCompliance = {
  // Right to be forgotten
  async deleteUserData(userId) {
    await Promise.all([
      userService.deleteUser(userId),
      analyticsService.anonymizeUser(userId),
      loggingService.purgeUserLogs(userId),
      backupService.scheduleUserDataPurge(userId)
    ]);
  },
  
  // Data portability
  async exportUserData(userId) {
    const userData = await userService.getUserData(userId);
    return {
      format: 'JSON',
      data: userData,
      timestamp: new Date().toISOString(),
      version: '1.0'
    };
  },
  
  // Consent management
  async updateConsent(userId, consentType, granted) {
    await consentService.updateConsent(userId, {
      type: consentType,
      granted: granted,
      timestamp: new Date().toISOString(),
      version: await getPrivacyPolicyVersion()
    });
  }
};
```