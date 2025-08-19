# Test Optimization Task Template

**Remove test noise and improve reliability - Zach's approach to systematic test cleanup.**

---

# [TASK_ID]: Optimize [TEST_SUITE] Tests (Tier [1|2|3])

**Created**: [YYYY-MM-DD]  
**Priority**: [Tier 1=Critical | Tier 2=Important | Tier 3=Nice-to-have]  
**Estimated Effort**: [S|M|L]  
**Agent**: [AVAILABLE | assigned-agent-name]  

## Context

**Test Problems**: [Describe specific test issues]
- Flaky tests: [X% failure rate]
- Slow tests: [average run time]
- Redundant tests: [duplicate coverage]
- Brittle tests: [break on minor changes]

**Business Impact**:
- CI pipeline delays: [X minutes per run]
- Developer productivity: [time lost debugging false failures]
- Deployment confidence: [reduced trust in test results]

**Current Metrics**:
- Total test count: [number]
- Failure rate: [percentage]
- Average run time: [duration]
- Coverage percentage: [current coverage]

## Scope Definition

**Target Test Suites**:
```
[List specific test directories or files]
tests/unit/
tests/integration/api/
tests/e2e/critical-flows/
```

**Optimization Goals**:
- [ ] Reduce flaky test failure rate to <2%
- [ ] Improve test run time by [X]%
- [ ] Eliminate redundant test coverage
- [ ] Maintain or improve overall coverage

**Exclusions**:
- [Critical tests that should not be modified]
- [Tests owned by other teams]
- [Performance benchmarking tests]

## Test Analysis Phase

### 1. Identify Problem Tests
```bash
# Generate flaky test report
npm run test:flaky-report     # Run tests 10x, identify failures
npm run test:slow-report      # Identify tests >5s runtime
npm run test:coverage-report  # Find redundant coverage
```

**Analysis checklist**:
- [ ] List top 10 flaky tests by failure rate
- [ ] Identify top 10 slowest tests
- [ ] Find tests with >80% code overlap
- [ ] Locate tests with external dependencies

### 2. Categorize Issues

**Flaky Test Categories**:
- [ ] **Timing issues**: Race conditions, async problems
- [ ] **External dependencies**: Network, file system, databases
- [ ] **Test isolation**: Shared state between tests
- [ ] **Environment sensitivity**: OS, browser, hardware dependent

**Performance Categories**:
- [ ] **Inefficient setup**: Heavy beforeEach operations
- [ ] **Large datasets**: Unnecessary data generation
- [ ] **Sequential operations**: Missing parallel execution
- [ ] **Real integrations**: Using actual services instead of mocks

## Systematic Optimization

### Phase 1: Fix Flaky Tests (40% effort)

**Timing Issues**:
```typescript
// Before: Race condition
it('should update status', async () => {
  service.updateStatus('pending');
  expect(service.getStatus()).toBe('pending'); // Flaky!
});

// After: Proper async handling
it('should update status', async () => {
  await service.updateStatus('pending');
  expect(service.getStatus()).toBe('pending');
});
```

**External Dependencies**:
```typescript
// Before: Real API calls
it('should fetch user data', async () => {
  const user = await api.getUser(123); // Flaky network!
});

// After: Mocked dependencies
it('should fetch user data', async () => {
  mockApi.getUser.mockResolvedValue(mockUser);
  const user = await service.getUser(123);
});
```

**Test Isolation**:
```typescript
// Ensure clean state
beforeEach(() => {
  jest.clearAllMocks();
  resetTestDatabase();
  clearLocalStorage();
});
```

### Phase 2: Improve Performance (30% effort)

**Optimize Setup/Teardown**:
```typescript
// Before: Heavy setup per test
beforeEach(async () => {
  await setupCompleteDatabase(); // Slow!
});

// After: Shared setup with cleanup
beforeAll(async () => {
  await setupTestDatabase();
});

beforeEach(() => {
  resetToCleanState(); // Fast!
});
```

**Parallel Execution**:
```typescript
// Enable parallel test execution
// jest.config.js
module.exports = {
  maxWorkers: 4,
  testTimeout: 10000,
};
```

**Mock Heavy Operations**:
```typescript
// Mock file system operations
jest.mock('fs/promises');
// Mock network calls
jest.mock('axios');
// Mock database queries
jest.mock('./database');
```

### Phase 3: Eliminate Redundancy (30% effort)

**Consolidate Similar Tests**:
```typescript
// Before: Repetitive tests
it('should validate email format', () => { /* test */ });
it('should validate email format with different case', () => { /* similar test */ });
it('should validate email with special characters', () => { /* similar test */ });

// After: Parameterized tests
it.each([
  ['valid@email.com', true],
  ['Valid@Email.Com', true],
  ['user+tag@domain.co.uk', true],
  ['invalid-email', false]
])('should validate email %s as %s', (email, expected) => {
  expect(validateEmail(email)).toBe(expected);
});
```

**Remove Duplicate Coverage**:
- [ ] Identify functions tested in multiple suites
- [ ] Keep comprehensive unit tests, remove integration duplicates
- [ ] Maintain critical path coverage in E2E tests only

## Validation Strategy

### Reliability Validation
```bash
# Run optimized tests multiple times
for i in {1..10}; do npm test && echo "Run $i: PASS" || echo "Run $i: FAIL"; done

# Expected: 0-1 failures out of 10 runs (<2% failure rate)
```

### Performance Validation
```bash
# Measure test performance improvements
npm run test:benchmark     # Before optimization
# Apply optimizations
npm run test:benchmark     # After optimization

# Expected: >20% improvement in total runtime
```

### Coverage Validation
```bash
# Ensure coverage maintained
npm run test:coverage

# Expected: Coverage maintained within 2% of original
```

## Success Criteria

**Reliability Targets**:
- [ ] Flaky test failure rate <2% over 10 runs
- [ ] No test timeouts in normal execution
- [ ] All tests pass consistently in CI/CD

**Performance Targets**:
- [ ] Total test suite runtime reduced by [X]%
- [ ] Individual test files run in <30s
- [ ] CI pipeline test phase <10 minutes

**Quality Targets**:
- [ ] Test coverage maintained within 2%
- [ ] No duplicate test scenarios
- [ ] All tests follow AAA (Arrange/Act/Assert) pattern

## Common Test Patterns

### Reliable Async Testing
```typescript
// Use proper async/await patterns
it('should handle async operation', async () => {
  // Arrange
  const mockData = { id: 1, name: 'test' };
  mockService.getData.mockResolvedValue(mockData);
  
  // Act
  const result = await component.loadData();
  
  // Assert
  expect(result).toEqual(mockData);
  expect(mockService.getData).toHaveBeenCalledTimes(1);
});
```

### Efficient Test Data
```typescript
// Use factory functions for test data
const createTestUser = (overrides = {}) => ({
  id: 1,
  name: 'Test User',
  email: 'test@example.com',
  ...overrides
});
```

### Proper Mocking
```typescript
// Mock at the right level
jest.mock('@/services/api', () => ({
  apiService: {
    get: jest.fn(),
    post: jest.fn()
  }
}));
```

## Rollback Plan

**Rollback Triggers**:
- Test failure rate increases above baseline
- Coverage drops by >5%
- Any critical functionality breaks

**Rollback Process**:
1. `git reset --hard [BASELINE_COMMIT]`
2. Analyze what caused the regression
3. Split optimization into smaller, safer changes

## Completion Checklist

- [ ] All reliability targets met
- [ ] Performance improvements achieved
- [ ] Test coverage maintained
- [ ] CI/CD pipeline validates optimizations
- [ ] Documentation updated with new test patterns
- [ ] Task moved to completed/ with metrics

## Metrics to Document

**Before Optimization**:
- Total tests: [number]
- Failure rate: [percentage]
- Runtime: [duration]
- Coverage: [percentage]

**After Optimization**:
- Total tests: [number]
- Failure rate: [percentage]
- Runtime: [duration]
- Coverage: [percentage]

**Improvement Summary**:
- Tests removed/consolidated: [number]
- Performance improvement: [percentage]
- Reliability improvement: [failure rate reduction]

---

**Agent Instructions**: Measure before/after. Focus on reliability over speed. Document patterns for future test development.
