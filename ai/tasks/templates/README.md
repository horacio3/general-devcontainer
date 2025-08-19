# Task Templates

**Standardized formats ensuring any AI agent can execute tasks systematically.**

## Template Categories

### Core Templates
- **`tech-debt-cleanup.md`** - Systematic debt reduction (Zach's migrations approach)
- **`code-standardization.md`** - Apply KISS/DRY patterns across codebase
- **`test-optimization.md`** - Remove noise, improve reliability
- **`performance-improvement.md`** - Targeted optimizations with benchmarks

### Specialized Templates
- **`security-hardening.md`** - Apply security patterns systematically
- **`dependency-update.md`** - Safe dependency management
- **`documentation-sync.md`** - Keep docs aligned with code
- **`refactoring-task.md`** - Large-scale code improvements

## Template Usage

1. **Copy template** to `/ai/tasks/active/`
2. **Fill in specifics** (context, scope, validation)
3. **Set priority tier** (1=critical, 2=important, 3=nice-to-have)
4. **Add unique identifier** (e.g., `T001-test-cleanup`)

## Template Standards

**Every template includes**:
- **Context**: Why this task exists
- **Scope**: Exact boundaries and limitations
- **Steps**: Systematic approach to completion
- **Validation**: How to verify success
- **Rollback**: How to undo if needed

**Template Requirements**:
- Under 200 lines (readable in single view)
- Agent-agnostic instructions
- Clear success/failure criteria
- Links to relevant standards and docs

## Example Task Flow

```markdown
# T001: Clean Up Flaky Tests (Tier 1)

## Context
Test suite has 15% flaky tests causing CI delays.
Impact: 30min average delay per PR.

## Scope
- Focus on `/tests/integration/` directory
- Target tests with >10% failure rate
- Do NOT modify core test framework

## Steps
1. Run test analytics: `npm run test:flaky-report`
2. Identify top 5 flaky tests by failure rate
3. For each test: analyze, fix, or remove
4. Validate: Run suite 10x, ensure <2% failure rate

## Validation
- [ ] Test failure rate <2% over 10 runs
- [ ] No reduction in test coverage
- [ ] CI pipeline runs complete in <15min

## Rollback
Revert commits if validation fails.
```

**Next**: Choose a template and create your first systematic task.
