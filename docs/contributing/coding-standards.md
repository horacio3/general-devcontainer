# Coding Standards

Coding standards, patterns, and best practices for all development work.

## File and Directory Organization

### Standard Directory Structure
```
project-root/
├── src/                    # Source code
│   ├── components/         # Reusable components/modules
│   ├── services/           # Business logic and external integrations
│   ├── utils/              # Pure utility functions
│   ├── types/              # Type definitions (TypeScript/interfaces)
│   └── config/             # Configuration and constants
├── tests/                  # Test files
├── docs/                   # Comprehensive documentation
├── ai/rules/               # AI-friendly quick reference
└── scripts/               # Build and utility scripts
```

### File Naming Conventions

**Components/Classes**: PascalCase
- `UserProfile.tsx`, `APIClient.py`, `DatabaseConnection.go`
- Represents instantiable entities

**Functions/Variables**: Language-specific conventions
- JavaScript/TypeScript/Java: camelCase (`getUserData`, `isLoggedIn`)
- Python/Go/Rust: snake_case (`get_user_data`, `is_logged_in`)

**Constants**: SCREAMING_SNAKE_CASE
- `API_BASE_URL`, `MAX_RETRY_ATTEMPTS`, `DEFAULT_TIMEOUT`
- Used for configuration values and fixed constants

**Files/Directories**: Context-dependent
- URLs and routes: kebab-case (`/user-profile`, `/api-docs`)
- General files: snake_case (`user_service.py`, `database_config.json`)
- Components: PascalCase (`UserProfile.tsx`)

## Error Handling and Validation

### Standard Error Structure
```typescript
interface StandardError {
  code: string;           // ERROR_CODE_FORMAT (uppercase with underscores)
  message: string;        // Human-readable message
  details?: unknown;      // Additional context for debugging
  timestamp: string;      // ISO 8601 timestamp
  traceId?: string;       // Request trace ID for distributed tracing
}
```

### Comprehensive Error Handling Pattern
```typescript
// Use Result pattern for better error handling
type Result<T> = 
  | { success: true; data: T }
  | { success: false; error: StandardError };

async function processUserData(input: unknown): Promise<Result<UserData>> {
  try {
    // 1. Input validation
    const validationResult = validateUserInput(input);
    if (!validationResult.success) {
      return validationResult;
    }

    // 2. Business logic
    const userData = await processValidatedData(validationResult.data);
    
    // 3. Success response
    return { success: true, data: userData };
    
  } catch (error) {
    // 4. Error logging with context
    logger.error('User data processing failed', {
      operation: 'processUserData',
      error: error instanceof Error ? error.message : 'Unknown error',
      input: sanitizeForLogging(input),
      traceId: getTraceId()
    });
    
    // 5. Structured error response
    return {
      success: false,
      error: {
        code: 'USER_PROCESSING_FAILED',
        message: 'Unable to process user data',
        details: error instanceof Error ? error.message : 'Unknown error',
        timestamp: new Date().toISOString(),
        traceId: getTraceId()
      }
    };
  }
}
```

### Input Validation Patterns
```typescript
// Validation at system boundaries
function validateUserInput(input: unknown): Result<ValidatedUserData> {
  // Type guard pattern
  if (!input || typeof input !== 'object') {
    return {
      success: false,
      error: {
        code: 'INVALID_INPUT_TYPE',
        message: 'Input must be an object',
        timestamp: new Date().toISOString()
      }
    };
  }
  
  const data = input as Record<string, unknown>;
  
  // Required field validation with specific error codes
  const requiredFields = ['email', 'name'] as const;
  for (const field of requiredFields) {
    if (!data[field] || typeof data[field] !== 'string') {
      return {
        success: false,
        error: {
          code: `MISSING_${field.toUpperCase()}`,
          message: `${field} is required and must be a string`,
          timestamp: new Date().toISOString()
        }
      };
    }
  }
  
  // Format validation
  if (!isValidEmail(data.email as string)) {
    return {
      success: false,
      error: {
        code: 'INVALID_EMAIL_FORMAT',
        message: 'Email format is invalid',
        timestamp: new Date().toISOString()
      }
    };
  }
  
  return {
    success: true,
    data: {
      email: data.email as string,
      name: data.name as string
    }
  };
}
```

## Logging and Observability

### Structured Logging Standards
```typescript
// Log context interface
interface LogContext {
  // Core identifiers
  userId?: string;
  sessionId?: string;
  requestId?: string;
  traceId?: string;
  
  // Business context
  operation: string;
  resource?: string;
  action?: string;
  
  // Technical context
  duration?: number;
  statusCode?: number;
  method?: string;
  path?: string;
  
  // Performance metrics
  memoryUsage?: number;
  cpuTime?: number;
  
  // Additional structured data
  metadata?: Record<string, unknown>;
}

// Usage examples by log level
class Logger {
  error(message: string, context: LogContext) {
    // For system failures, exceptions, security events
    this.log('ERROR', message, context);
  }
  
  warn(message: string, context: LogContext) {
    // For recoverable issues, deprecated usage, performance degradation
    this.log('WARN', message, context);
  }
  
  info(message: string, context: LogContext) {
    // For significant business events, state changes
    this.log('INFO', message, context);
  }
  
  debug(message: string, context: LogContext) {
    // For detailed debugging (development/staging only)
    if (process.env.NODE_ENV !== 'production') {
      this.log('DEBUG', message, context);
    }
  }
}
```

### Security-Aware Logging
```typescript
// Sanitize sensitive data before logging
function sanitizeForLogging(data: unknown): unknown {
  if (typeof data !== 'object' || data === null) {
    return data;
  }
  
  const sensitive = ['password', 'token', 'secret', 'key', 'authorization'];
  const sanitized = { ...data as Record<string, unknown> };
  
  for (const key in sanitized) {
    if (sensitive.some(s => key.toLowerCase().includes(s))) {
      sanitized[key] = maskSecret(sanitized[key] as string);
    }
  }
  
  return sanitized;
}

function maskSecret(value: string): string {
  if (!value || value.length < 8) return '***';
  return `${value.slice(0, 2)}***${value.slice(-2)}`;
}
```

## Security Implementation Patterns

### Authentication and Authorization
```typescript
// JWT validation with comprehensive error handling
function validateJWT(token: string): Result<UserClaims> {
  try {
    // 1. Basic format check
    if (!token || !token.startsWith('Bearer ')) {
      return {
        success: false,
        error: {
          code: 'INVALID_TOKEN_FORMAT',
          message: 'Token must be in Bearer format',
          timestamp: new Date().toISOString()
        }
      };
    }
    
    const jwtToken = token.slice(7); // Remove 'Bearer '
    
    // 2. Signature verification
    const decoded = jwt.verify(jwtToken, process.env.JWT_SECRET!) as JWTPayload;
    
    // 3. Expiration check
    if (decoded.exp && decoded.exp < Date.now() / 1000) {
      return {
        success: false,
        error: {
          code: 'TOKEN_EXPIRED',
          message: 'Token has expired',
          timestamp: new Date().toISOString()
        }
      };
    }
    
    // 4. Required claims validation
    const requiredClaims = ['userId', 'role'] as const;
    for (const claim of requiredClaims) {
      if (!decoded[claim]) {
        return {
          success: false,
          error: {
            code: 'MISSING_CLAIMS',
            message: `Token missing required claim: ${claim}`,
            timestamp: new Date().toISOString()
          }
        };
      }
    }
    
    return {
      success: true,
      data: decoded as UserClaims
    };
    
  } catch (error) {
    return {
      success: false,
      error: {
        code: 'TOKEN_VALIDATION_FAILED',
        message: 'Token validation failed',
        details: error instanceof Error ? error.message : 'Unknown error',
        timestamp: new Date().toISOString()
      }
    };
  }
}
```

### Input Sanitization Patterns
```typescript
// Comprehensive input sanitization
import DOMPurify from 'dompurify';
import { JSDOM } from 'jsdom';

const window = new JSDOM('').window;
const purify = DOMPurify(window);

interface SanitizationOptions {
  allowedTags?: string[];
  allowedAttributes?: string[];
  maxLength?: number;
  stripScripts?: boolean;
  allowLinks?: boolean;
}

function sanitizeInput(input: string, options: SanitizationOptions = {}): string {
  const {
    allowedTags = [],
    allowedAttributes = [],
    maxLength = 1000,
    stripScripts = true,
    allowLinks = false
  } = options;
  
  // 1. Length validation
  if (input.length > maxLength) {
    throw new Error(`Input exceeds maximum length of ${maxLength} characters`);
  }
  
  // 2. HTML sanitization
  let sanitized = purify.sanitize(input, {
    ALLOWED_TAGS: allowedTags,
    ALLOWED_ATTR: allowedAttributes,
    FORBID_SCRIPT: stripScripts
  });
  
  // 3. Link handling
  if (!allowLinks) {
    sanitized = sanitized.replace(/<a[^>]*>.*?<\/a>/gi, '');
  }
  
  // 4. Additional XSS protection
  sanitized = sanitized
    .replace(/javascript:/gi, '')
    .replace(/vbscript:/gi, '')
    .replace(/data:/gi, '')
    .replace(/on\w+=/gi, '');
  
  return sanitized.trim();
}
```

## Performance Optimization Patterns

### Async Operations and Concurrency
```typescript
// Efficient parallel processing with error handling
async function processItemsBatch<T, R>(
  items: T[], 
  processor: (item: T) => Promise<R>,
  options: {
    batchSize?: number;
    maxConcurrency?: number;
    retryAttempts?: number;
  } = {}
): Promise<Result<R[]>> {
  const {
    batchSize = 10,
    maxConcurrency = 5,
    retryAttempts = 3
  } = options;
  
  const results: R[] = [];
  const errors: Error[] = [];
  
  // Process in batches to control memory usage
  for (let i = 0; i < items.length; i += batchSize) {
    const batch = items.slice(i, i + batchSize);
    
    // Limit concurrency within each batch
    const semaphore = new Semaphore(maxConcurrency);
    
    const batchPromises = batch.map(async (item) => {
      await semaphore.acquire();
      
      try {
        const result = await retryOperation(
          () => processor(item),
          retryAttempts
        );
        results.push(result);
      } catch (error) {
        errors.push(error as Error);
        logger.warn('Item processing failed', {
          operation: 'processItemsBatch',
          error: error instanceof Error ? error.message : 'Unknown error',
          batchIndex: Math.floor(i / batchSize),
          itemIndex: batch.indexOf(item)
        });
      } finally {
        semaphore.release();
      }
    });
    
    await Promise.all(batchPromises);
  }
  
  if (errors.length > 0 && results.length === 0) {
    return {
      success: false,
      error: {
        code: 'BATCH_PROCESSING_FAILED',
        message: `All items failed processing. ${errors.length} errors occurred.`,
        details: errors.map(e => e.message),
        timestamp: new Date().toISOString()
      }
    };
  }
  
  if (errors.length > 0) {
    logger.warn('Partial batch processing failure', {
      operation: 'processItemsBatch',
      totalItems: items.length,
      successCount: results.length,
      errorCount: errors.length
    });
  }
  
  return { success: true, data: results };
}
```

### Caching Strategies
```typescript
// Multi-layer caching with TTL and invalidation
interface CacheEntry<T> {
  data: T;
  timestamp: number;
  ttl: number;
  accessCount: number;
  lastAccessed: number;
}

class CacheManager<T> {
  private cache = new Map<string, CacheEntry<T>>();
  private readonly defaultTTL: number;
  private readonly maxSize: number;
  
  constructor(options: { defaultTTL?: number; maxSize?: number } = {}) {
    this.defaultTTL = options.defaultTTL || 5 * 60 * 1000; // 5 minutes
    this.maxSize = options.maxSize || 1000;
    
    // Cleanup expired entries periodically
    setInterval(() => this.cleanup(), this.defaultTTL);
  }
  
  async get(key: string, fetcher: () => Promise<T>, ttl?: number): Promise<T> {
    const entry = this.cache.get(key);
    const now = Date.now();
    
    // Check if cached entry is valid
    if (entry && (now - entry.timestamp) < entry.ttl) {
      entry.accessCount++;
      entry.lastAccessed = now;
      return entry.data;
    }
    
    // Fetch fresh data
    try {
      const data = await fetcher();
      
      // Store in cache
      this.set(key, data, ttl);
      
      return data;
    } catch (error) {
      // Return stale data if available and fetcher fails
      if (entry) {
        logger.warn('Using stale cache data due to fetch failure', {
          key,
          error: error instanceof Error ? error.message : 'Unknown error',
          staleness: now - entry.timestamp
        });
        return entry.data;
      }
      throw error;
    }
  }
  
  set(key: string, data: T, ttl?: number): void {
    // Evict oldest entries if cache is full
    if (this.cache.size >= this.maxSize) {
      this.evictLRU();
    }
    
    this.cache.set(key, {
      data,
      timestamp: Date.now(),
      ttl: ttl || this.defaultTTL,
      accessCount: 1,
      lastAccessed: Date.now()
    });
  }
  
  private evictLRU(): void {
    let oldestKey = '';
    let oldestTime = Date.now();
    
    for (const [key, entry] of this.cache) {
      if (entry.lastAccessed < oldestTime) {
        oldestTime = entry.lastAccessed;
        oldestKey = key;
      }
    }
    
    if (oldestKey) {
      this.cache.delete(oldestKey);
    }
  }
  
  private cleanup(): void {
    const now = Date.now();
    const expiredKeys: string[] = [];
    
    for (const [key, entry] of this.cache) {
      if ((now - entry.timestamp) >= entry.ttl) {
        expiredKeys.push(key);
      }
    }
    
    expiredKeys.forEach(key => this.cache.delete(key));
    
    if (expiredKeys.length > 0) {
      logger.debug('Cache cleanup completed', {
        expiredEntries: expiredKeys.length,
        remainingEntries: this.cache.size
      });
    }
  }
}
```

## Testing Standards and Patterns

### Test Structure and Organization
```typescript
// Comprehensive test structure following AAA pattern
describe('UserService', () => {
  let userService: UserService;
  let mockDatabase: jest.Mocked<Database>;
  let mockEmailService: jest.Mocked<EmailService>;
  
  beforeEach(() => {
    // Fresh mocks for each test
    mockDatabase = {
      findById: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
      delete: jest.fn()
    };
    
    mockEmailService = {
      sendWelcomeEmail: jest.fn(),
      sendPasswordReset: jest.fn()
    };
    
    userService = new UserService(mockDatabase, mockEmailService);
  });
  
  describe('getUserById', () => {
    it('should return user data for valid ID', async () => {
      // Arrange
      const userId = 'user-123';
      const expectedUser = {
        id: userId,
        email: 'user@example.com',
        name: 'John Doe',
        createdAt: new Date('2024-01-01')
      };
      mockDatabase.findById.mockResolvedValue(expectedUser);
      
      // Act
      const result = await userService.getUserById(userId);
      
      // Assert
      expect(result.success).toBe(true);
      if (result.success) {
        expect(result.data).toEqual(expectedUser);
      }
      expect(mockDatabase.findById).toHaveBeenCalledWith(userId);
      expect(mockDatabase.findById).toHaveBeenCalledTimes(1);
    });
    
    it('should handle database errors gracefully', async () => {
      // Arrange
      const userId = 'user-123';
      const dbError = new Error('Database connection failed');
      mockDatabase.findById.mockRejectedValue(dbError);
      
      // Act
      const result = await userService.getUserById(userId);
      
      // Assert
      expect(result.success).toBe(false);
      if (!result.success) {
        expect(result.error.code).toBe('USER_FETCH_FAILED');
        expect(result.error.message).toContain('Unable to fetch user');
      }
    });
    
    it('should return not found error for non-existent user', async () => {
      // Arrange
      const userId = 'non-existent';
      mockDatabase.findById.mockResolvedValue(null);
      
      // Act
      const result = await userService.getUserById(userId);
      
      // Assert
      expect(result.success).toBe(false);
      if (!result.success) {
        expect(result.error.code).toBe('USER_NOT_FOUND');
      }
    });
  });
});
```

### Mock Patterns and Test Utilities
```typescript
// Reusable test utilities
class TestDataBuilder {
  static user(overrides: Partial<User> = {}): User {
    return {
      id: 'user-123',
      email: 'test@example.com',
      name: 'Test User',
      role: 'user',
      createdAt: new Date('2024-01-01'),
      updatedAt: new Date('2024-01-01'),
      ...overrides
    };
  }
  
  static apiResponse<T>(data: T, overrides: Partial<ApiResponse<T>> = {}): ApiResponse<T> {
    return {
      success: true,
      data,
      timestamp: new Date().toISOString(),
      ...overrides
    };
  }
}

// Test helpers for common scenarios
class TestHelpers {
  static async expectAsync<T>(
    promise: Promise<T>,
    expectation: (result: T) => void
  ): Promise<void> {
    const result = await promise;
    expectation(result);
  }
  
  static mockTimers(): {
    advance: (ms: number) => void;
    restore: () => void;
  } {
    jest.useFakeTimers();
    
    return {
      advance: (ms: number) => jest.advanceTimersByTime(ms),
      restore: () => jest.useRealTimers()
    };
  }
  
  static async waitForNextTick(): Promise<void> {
    await new Promise(resolve => process.nextTick(resolve));
  }
}
```

## Documentation and Code Comments

### API Documentation Standards
```typescript
/**
 * User management service providing CRUD operations and business logic.
 * 
 * Handles user registration, authentication, profile management, and
 * related business operations with proper validation and error handling.
 * 
 * @example
 * ```typescript
 * const userService = new UserService(database, emailService);
 * 
 * // Register a new user
 * const result = await userService.registerUser({
 *   email: 'user@example.com',
 *   name: 'John Doe'
 * });
 * 
 * if (result.success) {
 *   console.log('User registered:', result.data.id);
 * }
 * ```
 */
export class UserService {
  /**
   * Creates a new user account with validation and welcome email.
   * 
   * @param userData - User registration data
   * @param options - Registration options
   * @returns Promise resolving to registration result
   * 
   * @throws {ValidationError} When user data fails validation
   * @throws {DuplicateUserError} When user email already exists
   * @throws {ServiceUnavailableError} When external services are unavailable
   * 
   * @example
   * ```typescript
   * const result = await userService.registerUser(
   *   {
   *     email: 'new@example.com',
   *     name: 'Jane Smith',
   *     password: 'securePassword123'
   *   },
   *   {
   *     sendWelcomeEmail: true,
   *     requireEmailVerification: true
   *   }
   * );
   * 
   * if (!result.success) {
   *   console.error('Registration failed:', result.error.message);
   * }
   * ```
   */
  async registerUser(
    userData: UserRegistrationData,
    options: RegistrationOptions = {}
  ): Promise<Result<RegisteredUser>> {
    // Implementation with inline comments for complex logic
    
    // Validate input data using schema validation
    const validation = await this.validateRegistrationData(userData);
    if (!validation.success) {
      return validation;
    }
    
    // Check for existing user to prevent duplicates
    // Note: This creates a race condition in high-concurrency scenarios
    // Consider using database constraints or distributed locks for production
    const existingUser = await this.database.findByEmail(userData.email);
    if (existingUser) {
      return {
        success: false,
        error: {
          code: 'USER_ALREADY_EXISTS',
          message: 'A user with this email already exists',
          timestamp: new Date().toISOString()
        }
      };
    }
    
    // ... rest of implementation
  }
}
```

### Configuration Documentation
```typescript
/**
 * Application configuration interface with comprehensive documentation.
 * 
 * All configuration options should be documented with:
 * - Purpose and usage
 * - Default values
 * - Valid ranges or formats
 * - Environment variable names
 * - Examples
 */
interface AppConfig {
  /** 
   * Database connection configuration.
   * 
   * @example
   * ```typescript
   * {
   *   host: 'localhost',
   *   port: 5432,
   *   database: 'myapp',
   *   ssl: { rejectUnauthorized: false }
   * }
   * ```
   */
  database: {
    /** Database host (env: DB_HOST, default: 'localhost') */
    host: string;
    
    /** Database port (env: DB_PORT, default: 5432) */
    port: number;
    
    /** Database name (env: DB_NAME, required) */
    database: string;
    
    /** Username for authentication (env: DB_USER, required) */
    username: string;
    
    /** Password for authentication (env: DB_PASSWORD, required) */
    password: string;
    
    /** SSL configuration (env: DB_SSL, default: undefined) */
    ssl?: {
      /** Whether to reject unauthorized certificates (default: true in production) */
      rejectUnauthorized?: boolean;
      
      /** Path to CA certificate file */
      ca?: string;
    };
    
    /** Connection pool configuration */
    pool?: {
      /** Minimum connections (default: 2) */
      min?: number;
      
      /** Maximum connections (default: 10) */
      max?: number;
      
      /** Connection timeout in ms (default: 30000) */
      timeout?: number;
    };
  };
  
  /**
   * Redis cache configuration.
   * 
   * Optional - if not provided, caching will be disabled.
   * 
   * @example
   * ```typescript
   * {
   *   host: 'redis.example.com',
   *   port: 6379,
   *   password: 'secret',
   *   db: 0
   * }
   * ```
   */
  redis?: {
    /** Redis host (env: REDIS_HOST, default: 'localhost') */
    host: string;
    
    /** Redis port (env: REDIS_PORT, default: 6379) */
    port: number;
    
    /** Redis password (env: REDIS_PASSWORD, optional) */
    password?: string;
    
    /** Redis database number (env: REDIS_DB, default: 0, range: 0-15) */
    db?: number;
    
    /** Enable TLS (env: REDIS_TLS, default: false) */
    tls?: boolean;
  };
  
  /**
   * API configuration and limits.
   */
  api: {
    /** Server port (env: PORT, default: 3000, range: 1-65535) */
    port: number;
    
    /** Base URL for the API (env: API_BASE_URL, required in production) */
    baseUrl: string;
    
    /** JWT secret key (env: JWT_SECRET, required, min 32 chars) */
    jwtSecret: string;
    
    /** JWT token expiry (env: JWT_EXPIRY, default: '1h', format: zeit/ms) */
    jwtExpiry: string;
    
    /** Rate limiting configuration */
    rateLimit: {
      /** Requests per window (env: RATE_LIMIT_REQUESTS, default: 100) */
      requests: number;
      
      /** Window duration in ms (env: RATE_LIMIT_WINDOW, default: 900000 = 15min) */
      windowMs: number;
      
      /** Skip rate limiting for these IPs (env: RATE_LIMIT_SKIP, comma-separated) */
      skipIPs?: string[];
    };
  };
  
  /**
   * Logging configuration.
   */
  logging: {
    /** Log level (env: LOG_LEVEL, default: 'info', values: error|warn|info|debug) */
    level: 'error' | 'warn' | 'info' | 'debug';
    
    /** Log format (env: LOG_FORMAT, default: 'json', values: json|text) */
    format: 'json' | 'text';
    
    /** Enable request logging (env: LOG_REQUESTS, default: true) */
    logRequests: boolean;
    
    /** Fields to redact from logs (default: ['password', 'token', 'secret']) */
    redactFields: string[];
  };
}
```

## Code Review Guidelines

### Review Checklist

**Security Review:**
- [ ] No hardcoded secrets or credentials
- [ ] Input validation on all external data
- [ ] Authentication checks on protected endpoints
- [ ] Authorization checks for resource access
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS prevention (input sanitization)
- [ ] CSRF protection where applicable
- [ ] Secure headers implemented
- [ ] Rate limiting on public endpoints
- [ ] Logging doesn't expose sensitive data

**Error Handling Review:**
- [ ] All async operations have error handling
- [ ] Errors are logged with appropriate context
- [ ] User-facing errors don't expose system internals
- [ ] Error responses follow standard format
- [ ] Timeouts are configured for external calls
- [ ] Graceful degradation for non-critical failures
- [ ] Circuit breakers for external service calls

**Performance Review:**
- [ ] No obvious N+1 queries or performance bottlenecks
- [ ] Database queries are optimized and indexed
- [ ] Caching implemented where appropriate
- [ ] Async operations use proper concurrency control
- [ ] Memory leaks prevented (event listener cleanup)
- [ ] Large datasets are paginated
- [ ] File uploads have size limits
- [ ] Background jobs are used for heavy operations

**Code Quality Review:**
- [ ] Functions are single-purpose and well-named
- [ ] Code follows established patterns and conventions
- [ ] Complex logic is documented with comments
- [ ] Magic numbers/strings are replaced with constants
- [ ] Dependencies are necessary and up-to-date
- [ ] Dead code is removed
- [ ] TODOs have tracking tickets

**Testing Review:**
- [ ] New functionality has unit tests
- [ ] Critical paths have integration tests
- [ ] Edge cases and error scenarios are tested
- [ ] Tests are deterministic and isolated
- [ ] Test data is realistic but not production data
- [ ] Performance tests for critical operations
- [ ] Security tests for authentication/authorization

### Common Anti-Patterns to Flag

```typescript
// ❌ Missing error handling
const data = await apiCall(); // What if this fails?
const result = processData(data);

// ✅ Proper error handling
try {
  const data = await apiCall();
  const result = processData(data);
  return { success: true, data: result };
} catch (error) {
  logger.error('API operation failed', { error: error.message });
  return { success: false, error: mapToStandardError(error) };
}

// ❌ Hardcoded values
if (user.role === 'admin') { /* ... */ }
if (items.length > 50) { /* ... */ }

// ✅ Constants and configuration
const ADMIN_ROLES = ['admin', 'super_admin', 'system_admin'];
const MAX_ITEMS_PER_PAGE = config.pagination.maxItems;

if (ADMIN_ROLES.includes(user.role)) { /* ... */ }
if (items.length > MAX_ITEMS_PER_PAGE) { /* ... */ }

// ❌ Inconsistent error responses
throw new Error('Something went wrong');
return { error: 'Bad request' };
res.status(500).send('Server error');

// ✅ Consistent error format
return {
  success: false,
  error: {
    code: 'VALIDATION_FAILED',
    message: 'Request validation failed',
    details: validationErrors,
    timestamp: new Date().toISOString()
  }
};

// ❌ Blocking operations in async context
const results = [];
for (const item of items) {
  const result = await processItem(item); // Sequential processing
  results.push(result);
}

// ✅ Parallel processing with concurrency control
const results = await Promise.all(
  items.map(item => processItem(item))
);

// Or with controlled concurrency:
const results = await processInBatches(items, processItem, { concurrency: 5 });
```

This comprehensive coding standards document provides detailed guidance for all aspects of development. For quick reference during development, see the [Agent Rules - Coding Standards](/agents/rules/shared/coding-standards.md).
