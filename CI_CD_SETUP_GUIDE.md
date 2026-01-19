# CI/CD Setup Guide - GitHub Integration

## 🎯 Overview

This guide walks you through setting up automated regression testing for Charger AI using GitHub Actions.

## ✅ What's Already Done

Your CI/CD workflow is **ready to use**! Located at:
```
evals/.github/workflows/charger-ai-eval.yml
```

**Note:** The workflow is inside the `evals/` folder, so this entire folder should be pushed to GitHub as a complete project.

### Features Already Configured

✅ **Automatic Triggers:**
- Runs on PRs that modify `evals/**` files
- Runs on push to `main` branch
- Manual trigger via GitHub UI

✅ **Regression Detection:**
- Tests run automatically on code changes
- Quality gates enforce 95% pass rate
- Failed tests block PR merging

✅ **PR Comments:**
- Results automatically posted to PRs
- Shows pass/fail metrics
- Links to detailed reports

✅ **Report Generation:**
- JSON and HTML reports saved as artifacts
- Available for download for 30 days
- Detailed test results and metrics

## 🚀 Setup Steps

### Step 1: Initialize Git Repository

If not already a git repository:

```bash
cd /Users/suraj-trbo/developer

# Initialize git
git init

# Create .gitignore
cat > .gitignore << 'EOF'
# Evaluation reports
evals/reports/
evals/.cache/

# Environment variables
evals/.env

# Node modules
node_modules/

# OS files
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
*.swp
*.swo

# Logs
*.log
npm-debug.log*

# Promptfoo cache
.promptfoo/
EOF

# Add all files
git add .

# Initial commit
git commit -m "Initial commit: Charger AI Evaluation System

- Complete evaluation framework with Promptfoo
- 3-layer validation (syntax, schema, semantic)
- 31 test cases (60/25/15 distribution)
- Golden file ground truth validation
- CI/CD with GitHub Actions
- Comprehensive documentation

Co-Authored-By: Warp <agent@warp.dev>"
```

### Step 2: Create GitHub Repository

1. **Go to GitHub** and create a new repository
   - Repository name: `charger-ai-evals` (or your preferred name)
   - Description: "Automated quality evaluation system for Charger AI"
   - Visibility: Private (recommended) or Public
   - **DO NOT** initialize with README (we already have files)

2. **Push to GitHub:**
```bash
# Add remote (replace with your repository URL)
git remote add origin https://github.com/YOUR_USERNAME/charger-ai-evals.git

# Push to GitHub
git branch -M main
git push -u origin main
```

### Step 3: Add GitHub Secrets

**Critical: Add your OpenAI API key as a secret**

1. Go to your repository on GitHub
2. Click **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Add:
   - **Name:** `OPENAI_API_KEY`
   - **Secret:** Your OpenAI API key (starts with `sk-...`)
5. Click **Add secret**

### Step 4: Verify Workflow

1. Go to **Actions** tab in your repository
2. You should see "Charger AI Quality Check" workflow
3. Click **Run workflow** → **Run workflow** (manual trigger)
4. Watch it run! Should complete in ~30 seconds

Expected output:
```
✓ 10 tests passed
✓ Quality gates passed
✓ Reports uploaded
```

## 📊 How It Works

### On Pull Request

```
1. Developer opens PR with changes to evals/
2. GitHub Actions triggers automatically
3. Runs all evaluation tests
4. Posts results as PR comment
5. Blocks merge if tests fail (quality gate)
```

### On Push to Main

```
1. Code merged to main branch
2. GitHub Actions runs evaluation
3. Baseline metrics updated
4. Reports archived
```

### Manual Trigger

```
1. Go to Actions tab
2. Select "Charger AI Quality Check"
3. Click "Run workflow"
4. Choose branch and run
```

## 🎨 Example PR Comment

When tests run on a PR, you'll see:

```markdown
## 🤖 Charger AI Evaluation Results

| Metric | Value |
|--------|-------|
| Total Tests | 10 |
| Passed | ✅ 10 |
| Failed | ❌ 0 |
| Pass Rate | 100% |

🎉 **All tests passed!**

📊 [View detailed HTML report](https://github.com/...)
```

## 🚦 Quality Gates

### Current Configuration

**Configured in workflow (line 115-125):**
```yaml
- name: Check Quality Gate
  run: |
    FAILURES=$(jq -r '.results.stats.failures' results.json)
    if [ "$FAILURES" -gt 0 ]; then
      echo "::error::Quality gate failed: $FAILURES test(s) failed"
      exit 1
    fi
```

**Also in run-eval.sh:**
```bash
MIN_PASS_RATE=95        # Minimum 95% pass rate
MIN_SCHEMA_RATE=100     # 100% schema compliance
MIN_SEMANTIC_RATE=80    # 80% semantic accuracy
```

### What Happens When Tests Fail

❌ **PR is blocked from merging**
- Status check shows red ❌
- "Required checks failed" message
- Developer must fix before merge

✅ **When all tests pass:**
- Status check shows green ✅
- "All checks have passed"
- PR can be merged

## 🔧 Customizing the Workflow

### Change When Tests Run

Edit `.github/workflows/charger-ai-eval.yml`:

```yaml
# Run on all PRs (not just evals changes)
on:
  pull_request:

# Or run on specific branches
on:
  pull_request:
    branches:
      - main
      - develop
```

### Adjust Quality Gates

Edit `evals/scripts/run-eval.sh`:

```bash
# More strict
MIN_PASS_RATE=100       # Require 100% pass rate

# More lenient
MIN_PASS_RATE=80        # Allow 20% failures
```

### Add Slack Notifications

Add to workflow:

```yaml
- name: Notify Slack
  if: failure()
  uses: 8398a7/action-slack@v3
  with:
    status: ${{ job.status }}
    text: 'Charger AI evaluation failed!'
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

## 📈 Monitoring and Metrics

### View Test History

1. Go to **Actions** tab
2. Click on any workflow run
3. See:
   - Test results
   - Duration
   - Token usage
   - Artifacts (reports)

### Download Reports

1. Click on a workflow run
2. Scroll to **Artifacts**
3. Download:
   - `eval-results-json` - Machine-readable results
   - `eval-results-html` - Visual report

### Track Trends Over Time

Reports are saved for 30 days. You can:
- Compare pass rates over time
- Identify flaky tests
- Monitor token usage trends
- Spot performance regressions

## 🐛 Troubleshooting

### Issue: Workflow doesn't trigger

**Check:**
- Are you making changes to `evals/**` files?
- Is the workflow file in `.github/workflows/`?
- Is the file syntax valid? (check Actions tab for errors)

**Fix:**
```bash
# Validate workflow syntax
cat .github/workflows/charger-ai-eval.yml | yaml-language-server

# Or use GitHub's interface
# Settings → Actions → Enable workflows
```

### Issue: "OPENAI_API_KEY not set"

**Check:**
- Secret is added in repository settings
- Secret name is exactly `OPENAI_API_KEY`
- Secret has a valid API key value

**Fix:**
```
1. Go to Settings → Secrets → Actions
2. Click on OPENAI_API_KEY
3. Update value
4. Re-run workflow
```

### Issue: Tests pass locally but fail in CI

**Common causes:**
- Environment differences
- Cached data locally
- File path issues

**Debug:**
```yaml
# Add debug output to workflow
- name: Debug Environment
  run: |
    echo "Working directory: $PWD"
    echo "Files present:"
    ls -la evals/
    echo "API key set: ${OPENAI_API_KEY:+yes}"
```

### Issue: Reports not uploading

**Check:**
- File paths are correct relative to repo root
- Reports are being generated
- Artifacts step runs (check `if: always()`)

**Fix:**
```yaml
- name: Upload HTML Report
  if: always()  # Always run, even if tests fail
  uses: actions/upload-artifact@v4
  with:
    name: eval-results-html
    path: evals/reports/*.html  # Use wildcard
    retention-days: 30
```

## 🔐 Security Best Practices

### ✅ DO:
- Store API keys in GitHub Secrets
- Use `.gitignore` to exclude `.env` files
- Review workflow permissions regularly
- Limit secret access to required workflows
- Rotate API keys periodically

### ❌ DON'T:
- Commit API keys to repository
- Share secrets in PR comments
- Use personal API keys (use team/org keys)
- Skip security reviews for workflow changes
- Expose secrets in workflow logs

## 📝 Workflow File Explained

### Key Sections

**Triggers:**
```yaml
on:
  pull_request:        # On PR
  push:               # On push to main
  workflow_dispatch:  # Manual trigger
```

**Environment:**
```yaml
env:
  OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}
```

**Caching:**
```yaml
- name: Cache Promptfoo
  uses: actions/cache@v4
  # Speeds up subsequent runs
```

**Quality Gate:**
```yaml
- name: Check Quality Gate
  run: |
    # Fails the workflow if tests fail
    exit 1
```

## 🚀 Advanced: Multiple Environments

### Testing Staging vs Production

```yaml
jobs:
  test-staging:
    env:
      CHARGER_AI_ENDPOINT: ${{ secrets.STAGING_ENDPOINT }}
    # ... run tests
    
  test-production:
    needs: test-staging
    if: github.ref == 'refs/heads/main'
    env:
      CHARGER_AI_ENDPOINT: ${{ secrets.PROD_ENDPOINT }}
    # ... run tests
```

## 📊 Success Metrics

Track these metrics over time:

- **Pass Rate:** % of tests passing
- **Duration:** How long tests take
- **Token Usage:** API costs per run
- **Coverage:** Number of test cases
- **Stability:** How often same tests fail/pass

## 🎉 Next Steps

After setup is complete:

1. ✅ Make a test change to `evals/` directory
2. ✅ Create a PR to see CI/CD in action
3. ✅ Review the automated PR comment
4. ✅ Check the quality gate enforcement
5. ✅ Download and review reports

## 📚 Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Promptfoo CI/CD Guide](https://www.promptfoo.dev/docs/integrations/ci-cd/)
- [Your README.md](./README.md) - Main documentation
- [QUICKSTART.md](./QUICKSTART.md) - Getting started

## 🆘 Support

**Issues with CI/CD?**
1. Check workflow logs in Actions tab
2. Review this guide's troubleshooting section
3. Verify GitHub secrets are set correctly
4. Test locally first with `./scripts/run-eval.sh`

---

**Setup Date:** January 19, 2026  
**Status:** ✅ Ready to deploy  
**Next Action:** Push to GitHub and add API key secret
