# Coding Standards - AI Quick Reference

**Essential coding patterns with KISS/DRY principles for consistent, maintainable code generation.**

## Core Principles (Zach's Approach)

### KISS - Keep It Simple, Stupid
- **Prefer clarity over cleverness** - Code should be readable by junior developers
- **Avoid premature optimization** - Simple code first, optimize only when needed
- **Reduce cognitive load** - Functions should do one thing well
- **Early returns over nesting** - Reduce complexity with guard clauses

### DRY - Don't Repeat Yourself
- **Extract common patterns** - If you copy-paste, extract to utility
- **Single source of truth** - Configuration, validation, business rules
- **Reusable components** - Build once, use everywhere
- **Shared utilities** - Common operations in centralized functions

### Essential Rules
1. **Function length**: <50 lines (if longer, extract helpers)
2. **Parameter count**: <5 parameters (use objects for complex inputs)
3. **Cyclomatic complexity**: <10 (reduce nested conditions)
4. **No magic numbers**: Use named constants
5. **No code duplication**: Extract to shared utilities

For comprehensive guides, see [/docs/contributing/coding-standards.md](/docs/contributing/coding-standards.md).

## Naming Conventions

**Components/Classes**: `PascalCase`
**Functions/Variables**: `camelCase` (JS/TS/Java) or `snake_case` (Python/Go)
**Constants**: `SCREAMING_SNAKE_CASE`
**Files**: `PascalCase` (components) or `snake_case` (others)
**URLs/Routes**: `kebab-case`

## File Organization (DRY Structure)

```
src/
├── components/     # Reusable UI/business components
│   ├── shared/     # Common components (DRY)
│   └── pages/      # Page-specific components
├── services/       # Business logic and integrations
│   ├── api/        # API communication patterns
│   └── business/   # Domain logic
├── utils/          # Pure utility functions (DRY)
│   ├── validation/ # Shared validation logic
│   ├── formatting/ # Common formatters
│   └── helpers/    # General utilities
├── hooks/          # Shared React hooks (DRY)
├── types/          # Type definitions
└── config/         # Configuration constants (single source)
```

## Error Handling Pattern

```typescript
// Standard Result type
type Result<T> = 
  | { success: true; data: T }
  | { success: false; error: StandardError };

// Standard error format
interface StandardError {
  code: string;        // ERROR_CODE_FORMAT
  message: string;     // Human readable
  timestamp: string;   // ISO timestamp
  details?: unknown;   // Debug info
}

// Template
try {
  const result = await operation();
  return { success: true, data: result };
} catch (error) {
  logger.error('Operation failed', { operation: 'operationName', error });
  return {
    success: false,
    error: {
      code: 'OPERATION_FAILED',
      message: 'Operation could not be completed',
      timestamp: new Date().toISOString()
    }
  };
}
```

## Input Validation

```typescript
// Always validate at boundaries
function validateInput(input: unknown): Result<ValidData> {
  if (!input || typeof input !== 'object') {
    return { success: false, error: { code: 'INVALID_TYPE', message: 'Invalid input type' } };
  }
  // Validate required fields
  // Validate formats
  // Return validated data
}
```

## Security Essentials

```typescript
// Never hardcode secrets
const config = {
  apiKey: process.env.API_KEY,  // Good
  // apiKey: 'hardcoded-key'    // Never
};

// Sanitize inputs
const sanitized = sanitize(userInput, { maxLength: 1000, stripScripts: true });

// Mask secrets in logs
logger.info('Config loaded', { apiKey: maskSecret(config.apiKey) });
```

## Logging Standards

```typescript
// Structured logging with context
logger.error('message', {
  operation: 'operationName',
  userId?: string,
  requestId?: string,
  error: error.message,
  duration?: number
});

// Log levels: ERROR (failures), WARN (recoverable), INFO (events), DEBUG (dev only)
```

## Async Patterns

```typescript
// Parallel processing
const results = await Promise.all(items.map(processItem));

// Controlled concurrency for large datasets
const results = await processBatch(items, processItem, { concurrency: 5 });

// Always handle partial failures
const successful = results.filter(r => r.success);
const failed = results.filter(r => !r.success);
```

## Testing Pattern (AAA)

```typescript
describe('Service', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });
  
  it('should handle success case', async () => {
    // Arrange
    const input = { id: '123' };
    mockRepo.findById.mockResolvedValue(expectedData);
    
    // Act
    const result = await service.method(input);
    
    // Assert
    expect(result.success).toBe(true);
    expect(mockRepo.findById).toHaveBeenCalledWith('123');
  });
});
```

## Documentation

```typescript
/**
 * Brief description of what function does.
 * 
 * @param input - Description of parameter
 * @returns Description of return value
 * @throws {ErrorType} When this error occurs
 */
function processData(input: InputType): Promise<Result<OutputType>> {
  // Implementation
}
```

## KISS/DRY Examples

### KISS - Simplify Complex Code

```typescript
// ❌ Too complex (nested conditions, hard to read)
if (user && user.permissions && user.permissions.includes('admin')) {
  if (feature && feature.enabled && feature.config && feature.config.allowAccess) {
    if (timeWindow && timeWindow.start < Date.now() && timeWindow.end > Date.now()) {
      // do something
    }
  }
}

// ✅ KISS - Clear, readable functions
if (!canAccessAdminFeature(user)) return;
if (!isFeatureAvailable(feature)) return;
if (!isWithinTimeWindow(timeWindow)) return;
// do something

function canAccessAdminFeature(user: User): boolean {
  return user?.permissions?.includes('admin') ?? false;
}
```

### DRY - Eliminate Duplication

```typescript
// ❌ Repeated validation logic
function validateEmail(email: string) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function validateUserEmail(user: User) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(user.email); // Duplicate!
}

// ✅ DRY - Single validation source
import { validateEmail } from '@/utils/validation';

function validateUserEmail(user: User): boolean {
  return validateEmail(user.email);
}
```

## Anti-Patterns to Avoid

```typescript
// ❌ Magic numbers (violates KISS)
if (items.length > 50) { /* what's special about 50? */ }

// ✅ Named constants
const MAX_ITEMS_PER_PAGE = 50;
if (items.length > MAX_ITEMS_PER_PAGE) {}

// ❌ Complex nested conditions (violates KISS)
if (user?.permissions?.admin && feature?.enabled && config?.allowed) {}

// ✅ Early returns (KISS)
if (!user?.permissions?.admin) return false;
if (!feature?.enabled) return false;
if (!config?.allowed) return false;
return true;

// ❌ Repeated API patterns (violates DRY)
fetch('/api/users').then(r => r.json()).then(handleUsers);
fetch('/api/posts').then(r => r.json()).then(handlePosts);

// ✅ Extracted pattern (DRY)
const apiGet = (endpoint: string) => fetch(endpoint).then(r => r.json());
apiGet('/api/users').then(handleUsers);
apiGet('/api/posts').then(handlePosts);
```

## Quick Reference Links

- **Comprehensive Guide**: [/docs/contributing/coding-standards.md](/docs/contributing/coding-standards.md)
- **Security Guide**: [/docs/security/secure-coding.md](/docs/security/secure-coding.md)
- **Testing Guide**: [/docs/contributing/testing-standards.md](/docs/contributing/testing-standards.md)
- **API Standards**: [/docs/backend/api-design.md](/docs/backend/api-design.md)

## Code Review Checklist

- [ ] Error handling on all async operations
- [ ] Input validation at boundaries
- [ ] No hardcoded secrets or magic values
- [ ] Structured logging with context
- [ ] Tests for happy path and error cases
- [ ] Documentation for public APIs
- [ ] Security considerations addressed
