# Tech Debt Cleanup Task Template

**Based on Zach Davis's systematic migrations approach for manageable debt reduction.**

## Template Usage

1. Copy this file to `/ai/tasks/active/TXXX-descriptive-name.md`
2. Replace ALL `[PLACEHOLDER]` values with specifics
3. Set priority tier and add to task backlog
4. Any agent can pick up and execute systematically

---

# [TASK_ID]: [DESCRIPTIVE_TITLE] (Tier [1|2|3])

**Created**: [YYYY-MM-DD]  
**Priority**: [Tier 1=Critical | Tier 2=Important | Tier 3=Nice-to-have]  
**Estimated Effort**: [S|M|L] (Small=<4hrs, Medium=1-2days, Large=3-5days)  
**Agent**: [AVAILABLE | assigned-agent-name]  

## Context

**Problem**: [What tech debt exists and why it matters]

**Impact**: [Specific business/development impact with metrics if available]
- Developer time: [X hours/week]
- User experience: [specific issues]
- Maintenance cost: [technical overhead]

**Root Cause**: [Why this debt accumulated]

## Scope Definition

**Included**:
- [Specific files, directories, or components]
- [Exact boundaries of work]
- [Performance/quality targets]

**Excluded**:
- [What NOT to touch]
- [Dependencies to leave alone]
- [Future scope for separate tasks]

**Dependencies**:
- [ ] [Required tasks or approvals]
- [ ] [Team coordination needed]

## Systematic Approach

### Phase 1: Assessment
1. **Analyze current state**
   - [ ] Run relevant metrics/benchmarks
   - [ ] Identify all affected components
   - [ ] Document current behavior

2. **Create baseline measurements**
   - [ ] Performance metrics: [specific measurements]
   - [ ] Test coverage: [current percentage]
   - [ ] Code quality scores: [tools and targets]

### Phase 2: Implementation
3. **Apply KISS principle**
   - [ ] Remove unnecessary complexity
   - [ ] Simplify overly clever code
   - [ ] Reduce cyclomatic complexity

4. **Apply DRY principle**
   - [ ] Eliminate code duplication
   - [ ] Extract common patterns
   - [ ] Create reusable utilities

5. **Follow coding standards**
   - [ ] Apply `/ai/rules/shared/coding-standards.md`
   - [ ] Ensure consistent patterns
   - [ ] Add proper error handling

### Phase 3: Validation
6. **Comprehensive testing**
   - [ ] All existing tests pass
   - [ ] No reduction in test coverage
   - [ ] Performance meets or exceeds baseline

7. **Quality gates**
   - [ ] Code review checklist complete
   - [ ] Security scan passes
   - [ ] Documentation updated

## Success Criteria

**Must Have** (blocking):
- [ ] [Primary objective achieved with measurements]
- [ ] [No regression in functionality]
- [ ] [Performance within acceptable limits]

**Should Have** (important):
- [ ] [Secondary improvements]
- [ ] [Enhanced maintainability]
- [ ] [Better developer experience]

**Nice to Have** (bonus):
- [ ] [Additional optimizations]
- [ ] [Future-proofing improvements]

## Validation Steps

```bash
# Automated validation commands
[npm test]                    # All tests pass
[npm run lint]                # Code quality checks
[npm run build]               # Build succeeds
[npm run test:performance]    # Performance benchmarks
```

**Manual validation**:
- [ ] Feature works as expected in dev environment
- [ ] No console errors or warnings
- [ ] Code review passes team standards

## Rollback Plan

**If validation fails**:
1. Revert all changes: `git reset --hard [BASELINE_COMMIT]`
2. Document failure reasons and learnings
3. Update task with revised approach or split into smaller tasks

**Emergency rollback triggers**:
- Performance degradation >10%
- Test failure rate >2%
- Breaking changes to public APIs

## Completion Checklist

- [ ] All success criteria met
- [ ] Validation steps completed
- [ ] Documentation updated
- [ ] Task moved to `/ai/tasks/completed/`
- [ ] Learnings documented for future tasks

## Notes and Learnings

**Implementation notes**:
[Document decisions, gotchas, and insights during execution]

**Future improvements**:
[Ideas for follow-up tasks or optimizations]

**Team feedback**:
[Input from code reviews or testing]

---

**Agent Instructions**: Execute phases sequentially. Document progress in checkboxes. Move to completed/ when all criteria met.
