# Documentation Maintenance Procedures

Automated and manual processes to keep documentation current, accurate, and useful across all projects.

## Maintenance Philosophy

### Living Documentation Principles
1. **Single Source of Truth**: Each concept documented once, referenced everywhere
2. **Code-Driven Updates**: Documentation updates triggered by code changes
3. **Automated Validation**: Links, examples, and references verified in CI/CD
4. **Community Maintenance**: Easy contribution paths for all team members

### Quality Standards
- **Accuracy**: 95% of code examples must be functional and tested
- **Freshness**: 90% of documentation updated within 1 week of related code changes
- **Coverage**: 100% of public APIs and critical workflows documented
- **Accessibility**: Documentation must be searchable and navigable

## Automated Maintenance

### 1. Content Synchronization

**API Documentation Auto-Generation**
```yaml
# .github/workflows/docs-api-sync.yml
name: API Documentation Sync

on:
  push:
    paths: 
      - 'src/**/*.ts'
      - 'src/**/*.js'
      - 'lib/**/*.py'
      - 'api/**/*.go'

jobs:
  sync-api-docs:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Generate API documentation
        run: |
          # TypeScript/JavaScript
          if [ -f "package.json" ]; then
            npm run docs:api || npx typedoc --out docs/reference/api src/
          fi
          
          # Python
          if [ -f "requirements.txt" ]; then
            pip install sphinx sphinx-autodoc-typehints
            sphinx-build -b html docs/source docs/reference/api
          fi
          
          # Go
          if [ -f "go.mod" ]; then
            godoc -http=:6060 &
            wget -r -np -k -E http://localhost:6060/pkg/$(go list -m)/
          fi
      
      - name: Update essential patterns
        run: |
          # Extract common patterns from code
          python scripts/extract-patterns.py src/ > agents/rules/patterns-auto.md
          
          # Update usage examples
          python scripts/update-examples.py
      
      - name: Commit changes
        run: |
          git config --local user.email "action@github.com"
          git config --local user.name "GitHub Action"
          
          if [[ -n $(git status --porcelain) ]]; then
            git add docs/ agents/
            git commit -m "Auto-update documentation from code changes"
            git push
          fi
```

**Cross-Link Validation**
```yaml
# .github/workflows/docs-validation.yml
name: Documentation Validation

on:
  pull_request:
    paths: ['docs/**', 'agents/**', '*.md']
  schedule:
    - cron: '0 2 * * 1'  # Weekly on Mondays

jobs:
  validate-links:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Check internal links
        run: |
          # Check all markdown files for broken internal links
          find . -name "*.md" -not -path "*/node_modules/*" | \
          xargs grep -l "](/" | \
          xargs python scripts/validate-internal-links.py
      
      - name: Check external links
        uses: gaurav-nelson/github-action-markdown-link-check@v1
        with:
          config-file: '.github/markdown-link-config.json'
          
      - name: Validate code examples
        run: |
          # Extract and test code examples
          python scripts/test-code-examples.py docs/ agents/
```

**Example Testing Automation**
```python
# scripts/test-code-examples.py
import re
import subprocess
import tempfile
from pathlib import Path

def extract_code_blocks(md_content):
    """Extract code blocks with language annotations."""
    pattern = r'```(\w+)\n(.*?)\n```'
    return re.findall(pattern, md_content, re.DOTALL)

def test_javascript_code(code):
    """Test JavaScript/TypeScript code examples."""
    with tempfile.NamedTemporaryFile(mode='w', suffix='.js') as f:
        # Wrap in basic imports if needed
        test_code = f"""
        // Mock common imports
        const React = {{ memo: (x) => x, useCallback: (f) => f }};
        const clsx = (...args) => args.join(' ');
        
        {code}
        """
        f.write(test_code)
        f.flush()
        
        try:
            result = subprocess.run(['node', '--check', f.name], 
                                  capture_output=True, text=True)
            return result.returncode == 0, result.stderr
        except Exception as e:
            return False, str(e)

def test_python_code(code):
    """Test Python code examples."""
    try:
        compile(code, '<string>', 'exec')
        return True, None
    except SyntaxError as e:
        return False, str(e)

def main():
    docs_dir = Path('docs')
    agents_dir = Path('agents')
    
    failed_examples = []
    
    for md_file in docs_dir.rglob('*.md'):
        content = md_file.read_text()
        code_blocks = extract_code_blocks(content)
        
        for lang, code in code_blocks:
            if lang in ['javascript', 'typescript', 'js', 'ts']:
                success, error = test_javascript_code(code)
            elif lang == 'python':
                success, error = test_python_code(code)
            else:
                continue  # Skip other languages
            
            if not success:
                failed_examples.append({
                    'file': md_file,
                    'language': lang,
                    'error': error
                })
    
    if failed_examples:
        print("Failed code examples:")
        for example in failed_examples:
            print(f"  {example['file']}: {example['error']}")
        exit(1)
    else:
        print("All code examples validated successfully")

if __name__ == '__main__':
    main()
```

### 2. Pattern Extraction

**Automatic Pattern Discovery**
```python
# scripts/extract-patterns.py
import ast
import re
from pathlib import Path
from collections import Counter

def extract_react_patterns(file_path):
    """Extract common React patterns from TypeScript files."""
    content = file_path.read_text()
    patterns = []
    
    # Find component patterns
    component_match = re.search(r'const (\w+): React\.FC<([^>]+)> = ', content)
    if component_match:
        name, props = component_match.groups()
        patterns.append({
            'type': 'component',
            'name': name,
            'props': props
        })
    
    # Find hook usage patterns
    hook_matches = re.findall(r'const [^=]+ = (use\w+)\(', content)
    patterns.extend([{'type': 'hook', 'name': hook} for hook in hook_matches])
    
    return patterns

def extract_api_patterns(file_path):
    """Extract API endpoint patterns."""
    content = file_path.read_text()
    patterns = []
    
    # Find endpoint definitions
    endpoint_matches = re.findall(r"app\.(get|post|put|delete)\(['\"](.*?)['\"]")
    for method, path in endpoint_matches:
        patterns.append({
            'type': 'endpoint',
            'method': method.upper(),
            'path': path
        })
    
    return patterns

def generate_pattern_docs(patterns):
    """Generate documentation from extracted patterns."""
    component_patterns = [p for p in patterns if p['type'] == 'component']
    hook_patterns = [p for p in patterns if p['type'] == 'hook']
    
    doc = "# Extracted Code Patterns\n\n"
    
    if component_patterns:
        doc += "## Component Patterns\n\n"
        for pattern in component_patterns[:5]:  # Top 5
            doc += f"- **{pattern['name']}**: Props `{pattern['props']}`\n"
    
    if hook_patterns:
        hook_counts = Counter(p['name'] for p in hook_patterns)
        doc += "\n## Most Used Hooks\n\n"
        for hook, count in hook_counts.most_common(10):
            doc += f"- **{hook}**: Used {count} times\n"
    
    return doc

def main():
    src_dir = Path('src')
    all_patterns = []
    
    for file_path in src_dir.rglob('*.tsx'):
        patterns = extract_react_patterns(file_path)
        all_patterns.extend(patterns)
    
    for file_path in src_dir.rglob('*.js'):
        if 'api' in str(file_path) or 'server' in str(file_path):
            patterns = extract_api_patterns(file_path)
            all_patterns.extend(patterns)
    
    doc_content = generate_pattern_docs(all_patterns)
    print(doc_content)

if __name__ == '__main__':
    main()
```

## Manual Maintenance Procedures

### Weekly Documentation Review

**Review Checklist (Run Every Monday)**
```bash
#!/bin/bash
# scripts/weekly-docs-review.sh

echo "=== Weekly Documentation Review ==="

# 1. Check for outdated content
echo "Checking for files not updated in 30+ days..."
find docs/ agents/ -name "*.md" -mtime +30 | while read file; do
    echo "  Outdated: $file ($(stat -f "%Sm" -t "%Y-%m-%d" "$file"))"
done

# 2. Check for broken internal links
echo "\nChecking internal links..."
python scripts/validate-internal-links.py

# 3. Check for missing cross-references
echo "\nChecking for missing cross-references..."
grep -r "TODO:" docs/ agents/ || echo "No TODOs found"

# 4. Generate usage analytics
echo "\nGenerating usage analytics..."
if [ -f "analytics/docs-usage.py" ]; then
    python analytics/docs-usage.py
fi

# 5. Check for pattern updates needed
echo "\nChecking for new patterns to document..."
python scripts/find-undocumented-patterns.py

echo "\n=== Review Complete ==="
```

### Monthly Documentation Health Check

**Health Metrics Collection**
```python
# scripts/docs-health-check.py
import os
import re
from pathlib import Path
from datetime import datetime, timedelta

def check_coverage():
    """Check documentation coverage metrics."""
    metrics = {
        'total_md_files': 0,
        'files_with_links': 0,
        'files_with_examples': 0,
        'outdated_files': 0
    }
    
    cutoff_date = datetime.now() - timedelta(days=30)
    
    for md_file in Path('.').rglob('*.md'):
        if 'node_modules' in str(md_file):
            continue
            
        metrics['total_md_files'] += 1
        
        content = md_file.read_text()
        
        # Check for cross-links
        if re.search(r'\[.*\]\(/.*\.md\)', content):
            metrics['files_with_links'] += 1
        
        # Check for code examples
        if '```' in content:
            metrics['files_with_examples'] += 1
        
        # Check if outdated
        if datetime.fromtimestamp(md_file.stat().st_mtime) < cutoff_date:
            metrics['outdated_files'] += 1
    
    return metrics

def check_link_health():
    """Check internal link health."""
    broken_links = []
    
    for md_file in Path('.').rglob('*.md'):
        if 'node_modules' in str(md_file):
            continue
            
        content = md_file.read_text()
        
        # Find internal markdown links
        links = re.findall(r'\[.*?\]\((/.*?\.md.*?)\)', content)
        
        for link in links:
            # Remove anchors for file checking
            file_path = link.split('#')[0]
            target_path = Path(file_path[1:])  # Remove leading slash
            
            if not target_path.exists():
                broken_links.append({
                    'source': md_file,
                    'target': file_path,
                    'link': link
                })
    
    return broken_links

def generate_report(metrics, broken_links):
    """Generate health check report."""
    report = f"""
# Documentation Health Report
Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}

## Coverage Metrics
- Total markdown files: {metrics['total_md_files']}
- Files with cross-links: {metrics['files_with_links']} ({metrics['files_with_links']/metrics['total_md_files']*100:.1f}%)
- Files with examples: {metrics['files_with_examples']} ({metrics['files_with_examples']/metrics['total_md_files']*100:.1f}%)
- Outdated files (30+ days): {metrics['outdated_files']} ({metrics['outdated_files']/metrics['total_md_files']*100:.1f}%)

## Link Health
- Broken internal links: {len(broken_links)}
"""
    
    if broken_links:
        report += "\n## Broken Links\n"
        for link in broken_links:
            report += f"- {link['source']}: `{link['link']}`\n"
    
    return report

def main():
    print("Running documentation health check...")
    
    metrics = check_coverage()
    broken_links = check_link_health()
    
    report = generate_report(metrics, broken_links)
    
    # Save report
    report_path = Path('docs/health-reports') / f"health-{datetime.now().strftime('%Y-%m-%d')}.md"
    report_path.parent.mkdir(exist_ok=True)
    report_path.write_text(report)
    
    print(f"Health report saved to: {report_path}")
    
    # Print summary
    print("\n" + report)
    
    # Exit with error if issues found
    if broken_links or metrics['outdated_files'] > metrics['total_md_files'] * 0.2:
        exit(1)

if __name__ == '__main__':
    main()
```

### Quarterly Documentation Architecture Review

**Review Focus Areas**

1. **Structure Assessment**
   - Is the `/docs/` vs `/agents/rules/` division still effective?
   - Are there new component types that need documentation patterns?
   - Should any documentation be consolidated or split?

2. **Usage Analytics Review**
   - Which documentation sections are most/least accessed?
   - What are common search queries that fail?
   - Where do users drop off in the documentation journey?

3. **Team Feedback Integration**
   - Survey developers on documentation effectiveness
   - Collect suggestions for new patterns or improvements
   - Identify pain points in current documentation

4. **Technology Evolution**
   - Are new frameworks/tools requiring new documentation patterns?
   - Do existing patterns need updates for new technology versions?
   - Should deprecated patterns be removed?

## Contribution Workflows

### Documentation Pull Request Template

```markdown
# Documentation Update

## Type of Change
- [ ] New documentation (new feature/component)
- [ ] Update existing documentation (changes to existing feature)
- [ ] Fix documentation (corrections, broken links)
- [ ] Restructure documentation (organization improvements)

## Changes Made
<!-- Describe what documentation was added/changed -->

## Validation Checklist
- [ ] All internal links tested and working
- [ ] Code examples tested and functional
- [ ] Cross-references added where appropriate
- [ ] AI-friendly patterns updated in `/agents/rules/`
- [ ] Comprehensive guides updated in `/docs/`

## Related Issues
<!-- Link to any related issues or PRs -->

## Testing
<!-- How were the documentation changes validated? -->

---

**For Reviewers:**
- Verify all links work correctly
- Test any code examples
- Check that both human and AI documentation are updated consistently
- Ensure changes follow established patterns
```

### Team Contribution Guidelines

**Documentation Standards**

1. **When to Update Documentation**
   - Any new feature or API endpoint
   - Changes to existing behavior
   - Bug fixes that reveal documentation gaps
   - Architecture or deployment changes

2. **Where to Document**
   - **Quick patterns**: `/agents/rules/[component]/essentials.md`
   - **Detailed guides**: `/docs/guides/[topic].md`
   - **API reference**: `/docs/reference/[component]/`
   - **Architecture**: `/docs/architecture/`

3. **Documentation Review Process**
   - All PRs with code changes must include documentation updates
   - Documentation-only PRs need one approval from team lead
   - Major documentation restructuring needs architecture review

## Success Metrics and Monitoring

### Key Performance Indicators

```yaml
# Example metrics configuration
metrics:
  coverage:
    target: 95%
    measurement: "Percentage of public APIs documented"
    
  freshness:
    target: 90%
    measurement: "Percentage of docs updated within 7 days of code changes"
    
  accuracy:
    target: 98%
    measurement: "Percentage of code examples that execute successfully"
    
  usability:
    target: 85%
    measurement: "Team satisfaction score from quarterly survey"
    
  adoption:
    target: 80%
    measurement: "Percentage of AI-generated code following documented patterns"
```

### Monitoring Dashboard

```python
# Example monitoring integration
def collect_docs_metrics():
    return {
        'total_pages': count_markdown_files(),
        'broken_links': len(find_broken_links()),
        'outdated_pages': count_outdated_files(),
        'code_examples_tested': count_tested_examples(),
        'cross_references': count_cross_links(),
        'last_updated': get_last_update_time()
    }

# Send to monitoring system
metrics = collect_docs_metrics()
monitoring_client.send_metrics('documentation', metrics)
```

---

**Implementation Timeline:**
- **Week 1**: Set up automated validation workflows
- **Week 2**: Implement pattern extraction scripts
- **Week 3**: Establish manual review procedures
- **Week 4**: Configure monitoring and metrics collection
- **Monthly**: Run health checks and generate reports
- **Quarterly**: Conduct architecture reviews and team feedback sessions
