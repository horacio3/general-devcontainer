# Task Distribution Template

**Zach's approach: "I can slack Devon and say Devon can you pick up the next task"**

## Agent Task Coordination

### Task Assignment Protocol

**Any agent can**:
1. **Browse active tasks** in `/ai/tasks/active/`
2. **Claim a task** by updating the agent field
3. **Execute systematically** following the template
4. **Document progress** in real-time
5. **Request help** if blocked

**Task claiming format**:
```markdown
**Agent**: ai-assistant-claude (claimed 2024-01-15 14:30)
**Status**: IN_PROGRESS
**Progress**: Phase 1 complete, starting Phase 2
```

### Multi-Agent Collaboration

**When to collaborate**:
- Task requires multiple specialties (frontend + backend)
- Large task that can be parallelized
- Complex task needing review/validation
- Knowledge transfer for learning

**Collaboration pattern**:
```markdown
**Primary Agent**: backend-specialist
**Supporting Agents**: 
- frontend-developer (UI component updates)
- qa-expert (test validation)
**Coordination**: Update this section with progress and handoffs
```

### Task Handoff Protocol

**When handing off a task**:
1. **Document current state** - What's completed, what's next
2. **Update task status** - Mark as "HANDOFF_READY"
3. **Tag next agent** - Specific assignment or "AVAILABLE"
4. **Include context** - Any discoveries or blockers

**Handoff example**:
```markdown
**Handoff Note**: @qa-expert
Completed code changes, all unit tests pass.
Ready for integration testing phase.
Note: Found edge case with large file uploads (documented in comments).
```

## Task Queue Management

### Priority-Based Distribution

**Agent selection by capability**:
- **Tier 1 tasks**: Most experienced agents first
- **Learning tasks**: Junior agents with senior oversight
- **Specialized tasks**: Domain experts (security, performance, etc.)
- **General tasks**: Any available agent

**Queue processing**:
1. Check Tier 1 tasks first
2. If no Tier 1, take highest-impact Tier 2
3. Fill downtime with Tier 3 tasks
4. Always document time spent for estimation improvement

### Load Balancing

**Avoid agent overload**:
- Max 1 Large task per agent
- Max 2 Medium tasks per agent
- Unlimited Small tasks (but coordinate)

**Task size guidelines**:
- **Small**: <4 hours, single file/component changes
- **Medium**: 1-2 days, multiple files, requires testing
- **Large**: 3-5 days, cross-cutting changes, needs coordination

## Communication Patterns

### Status Updates

**Daily standup format** (for complex tasks):
```markdown
**Yesterday**: Completed Phase 1 analysis, identified 12 flaky tests
**Today**: Working on Phase 2 - fixing race conditions
**Blockers**: Need clarification on test timeout policy
```

### Escalation Process

**When to escalate**:
- Blocked for >2 hours on technical issue
- Scope creep beyond original task definition
- Need architectural decision
- Task reveals larger systemic issue

**Escalation format**:
```markdown
**ESCALATION**: T001 - Test Suite Cleanup
**Issue**: Found 40% of codebase uses deprecated testing patterns
**Impact**: Original scope would only fix surface issues
**Recommendation**: Split into T001 (quick fixes) + T050 (full migration)
**Next Action Needed**: Architectural review and scope decision
```

## Knowledge Sharing

### Learning from Tasks

**After each task**:
1. **Document patterns** that worked well
2. **Capture gotchas** and edge cases
3. **Update templates** with new insights
4. **Share with team** - what others should know

**Knowledge capture format**:
```markdown
**Pattern Discovery**: Async test reliability
**What worked**: Adding explicit `waitFor` instead of `setTimeout`
**Code example**: 
// Instead of: setTimeout(() => expect(result).toBe(expected), 100)
// Use: await waitFor(() => expect(result).toBe(expected))
**Apply to**: Update test-optimization template with this pattern
```

### Skill Development

**Cross-training opportunities**:
- Pair programming on complex tasks
- Code review participation
- Template improvement contributions
- Domain expertise sharing

**Mentorship assignments**:
- Senior agents guide junior agents on first tasks
- Domain experts lead specialized tasks
- Knowledge transfer during handoffs

## Metrics and Feedback

### Task Execution Metrics

**Track for improvement**:
- Actual vs estimated effort
- Success rate by task type
- Handoff efficiency
- Agent utilization
- Quality outcomes

**Monthly review format**:
```markdown
**Agent Performance**: claude-assistant
**Tasks Completed**: 12 (8 solo, 4 collaborative)
**Average Accuracy**: Estimates within 20% of actual
**Specialization**: Strong in test optimization, learning security patterns
**Growth Areas**: Frontend component patterns, performance optimization
```

### Continuous Improvement

**Template evolution**:
- Update based on task outcomes
- Add new patterns from successful approaches
- Remove or simplify ineffective steps
- Incorporate team feedback

**Process refinement**:
- Adjust task sizing based on actual completion times
- Improve handoff protocols based on collaboration success
- Enhance escalation triggers based on blocker patterns

---

**Agent Instructions**: Use this for coordination. Update your status frequently. Ask for help early. Document learnings for the team.
