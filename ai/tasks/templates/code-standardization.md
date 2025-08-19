# Code Standardization Task Template

**Systematic application of KISS/DRY principles and coding standards across the codebase.**

---

# [TASK_ID]: Apply [STANDARD_NAME] to [SCOPE] (Tier [1|2|3])

**Created**: [YYYY-MM-DD]  
**Priority**: [Tier 1=Critical | Tier 2=Important | Tier 3=Nice-to-have]  
**Estimated Effort**: [S|M|L]  
**Agent**: [AVAILABLE | assigned-agent-name]  

## Context

**Inconsistency Problem**: [Describe pattern violations or inconsistencies]

**Standard to Apply**: [Reference to specific standard]
- **KISS violations**: [Overly complex code that needs simplification]
- **DRY violations**: [Code duplication that needs extraction]
- **Pattern inconsistencies**: [Deviations from established patterns]

**Business Impact**:
- Maintenance difficulty: [specific issues]
- Developer onboarding time: [time impact]
- Bug introduction risk: [consistency reduces errors]

## Scope Definition

**Target Files/Directories**:
```
[List specific paths to standardize]
src/components/forms/
src/services/api/
src/utils/validation/
```

**Standards to Apply**:
- [ ] Naming conventions (PascalCase, camelCase, etc.)
- [ ] Error handling patterns
- [ ] Async/await patterns
- [ ] Input validation approaches
- [ ] Logging format
- [ ] File organization

**Exclusions**:
- [Files or patterns to leave unchanged]
- [Third-party code or legacy components]

## KISS Principle Application

### Identify Complexity
1. **Find overly complex functions**
   - [ ] Functions >50 lines
   - [ ] Cyclomatic complexity >10
   - [ ] Nested ternary operators
   - [ ] Deep conditional nesting (>3 levels)

2. **Simplification targets**
   - [ ] Replace complex conditions with helper functions
   - [ ] Extract inline logic to named functions
   - [ ] Reduce parameter count (<5 parameters)
   - [ ] Use early returns to reduce nesting

### Implementation Steps
```typescript
// Before: Complex nested logic
if (user && user.permissions && user.permissions.includes('admin')) {
  if (feature.enabled && feature.config) {
    // complex logic
  }
}

// After: Simple, readable checks
if (!canAccessAdminFeature(user, feature)) return;
// main logic
```

## DRY Principle Application

### Identify Duplication
1. **Code duplication patterns**
   - [ ] Similar functions in multiple files
   - [ ] Repeated validation logic
   - [ ] Copy-pasted components
   - [ ] Identical API call patterns

2. **Extract to reusable utilities**
   - [ ] Create shared validation functions
   - [ ] Extract common API patterns
   - [ ] Create reusable hook/component patterns
   - [ ] Centralize configuration constants

### Implementation Steps
```typescript
// Before: Duplicated validation
function validateEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

// After: Shared utility
import { validateEmail } from '@/utils/validation';
```

## Systematic Execution

### Phase 1: Analysis (30% of effort)
1. **Scan for violations**
   - [ ] Run linting tools to identify patterns
   - [ ] Use code analysis tools (SonarQube, etc.)
   - [ ] Manual review of target files

2. **Prioritize changes**
   - [ ] High-impact violations (frequently used code)
   - [ ] Safety violations (error-prone patterns)
   - [ ] Consistency violations (team confusion)

### Phase 2: Implementation (50% of effort)
3. **Apply standards systematically**
   - [ ] Start with utilities and shared code
   - [ ] Apply to components using utilities
   - [ ] Update integration points

4. **Follow coding standards checklist**
   - [ ] Error handling: Use Result<T> pattern
   - [ ] Input validation: Validate at boundaries
   - [ ] Async patterns: Proper Promise handling
   - [ ] Logging: Structured logging with context
   - [ ] Documentation: JSDoc for public APIs

### Phase 3: Validation (20% of effort)
5. **Comprehensive testing**
   - [ ] All tests pass
   - [ ] No functionality regression
   - [ ] Performance maintained or improved

6. **Quality verification**
   - [ ] Linting passes without warnings
   - [ ] Code review standards met
   - [ ] Documentation updated

## Success Criteria

**Measurable Improvements**:
- [ ] Cyclomatic complexity reduced by [X]%
- [ ] Code duplication reduced by [X] instances
- [ ] Linting warnings reduced by [X]%
- [ ] File organization follows standards 100%

**Qualitative Improvements**:
- [ ] Code more readable and maintainable
- [ ] Consistent patterns across target scope
- [ ] Easier onboarding for new developers
- [ ] Reduced cognitive load for code reviews

## Validation Commands

```bash
# Automated checks
npm run lint                  # Style and pattern consistency
npm run test                  # Functionality preserved
npm run test:coverage         # Coverage maintained
npm run build                 # Build success

# Code quality metrics
npm run analyze:complexity    # Complexity measurements
npm run analyze:duplication   # Duplication detection
```

## Common Standardization Patterns

### Error Handling Standardization
```typescript
// Apply consistent Result<T> pattern
type Result<T> = 
  | { success: true; data: T }
  | { success: false; error: StandardError };
```

### Validation Standardization
```typescript
// Consistent validation approach
function validateInput<T>(input: unknown, schema: Schema<T>): Result<T> {
  // Standardized validation logic
}
```

### API Pattern Standardization
```typescript
// Consistent API service pattern
class ApiService {
  async request<T>(config: RequestConfig): Promise<Result<T>> {
    // Standardized request handling
  }
}
```

## Rollback Plan

**Rollback triggers**:
- Any test failures after standardization
- Performance degradation >5%
- Breaking changes to existing APIs

**Rollback process**:
1. `git reset --hard [BASELINE_COMMIT]`
2. Document what caused the need to rollback
3. Split task into smaller, safer chunks

## Completion Checklist

- [ ] All target files follow specified standards
- [ ] No regression in functionality or performance
- [ ] Code review completed and approved
- [ ] Documentation updated with new patterns
- [ ] Task moved to completed with lessons learned

---

**Agent Instructions**: Focus on one standard at a time. Measure before/after. Document patterns for future tasks.
