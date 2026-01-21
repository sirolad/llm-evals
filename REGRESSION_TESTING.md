# 🔄 Regression Testing Guide

Automated regression testing suite for tracking Charger AI performance over time and detecting quality degradation.

## 📋 Overview

The regression testing suite provides:
- **Baseline Comparison**: Compare current results against a saved baseline
- **Trend Analysis**: Track performance metrics over time
- **Automated Alerts**: Detect regressions automatically
- **Historical Tracking**: Maintain history of all evaluation runs

## 🚀 Quick Start

### 1. Create Your First Baseline

Run an evaluation and save it as your baseline:

```bash
./scripts/run-regression.sh --save-baseline
```

This becomes your reference point for detecting regressions.

### 2. Run Regression Tests

After making changes, run regression tests:

```bash
./scripts/run-regression.sh
```

This will:
1. Run a full evaluation
2. Compare results with baseline
3. Report any regressions detected
4. Save results to history

### 3. Analyze Trends

View performance trends over time:

```bash
./scripts/analyze-trends.sh
```

## 📊 Understanding Results

### Regression Detection

The suite detects regressions when:
- **Pass rate drops** by more than 5%
- **Failed tests increase** by more than 2
- **New test failures** appear

### Output Example

```
╔════════════════════════════════════════════════════╗
║            Regression Comparison                   ║
╚════════════════════════════════════════════════════╝

Metric                    Baseline         Current          Change
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total Tests                     31              31          ✓ Same
Passed                          29              28              -1
Failed                           2               3              +1
Pass Rate                   93.5%           90.3%          -3.2%

╔════════════════════════════════════════════════════╗
║   ⚠️  REGRESSION DETECTED! ⚠️                       ║
╚════════════════════════════════════════════════════╝

Issues found:
  ✗ Pass rate dropped by -3.2% (threshold: -5.0%)
  ✗ Failures increased by 1 (threshold: 2)
```

## 🛠️ Usage Scenarios

### Scenario 1: Before Deploying Changes

```bash
# Run regression test before merging PR
./scripts/run-regression.sh

# If no regression detected, safe to deploy
# If regression detected, investigate and fix
```

### Scenario 2: Update Baseline After Improvements

When you intentionally improve the system:

```bash
# Run evaluation
./scripts/run-regression.sh

# If results are better, update baseline
./scripts/run-regression.sh --save-baseline
```

### Scenario 3: Compare Without Running

If you already have recent results:

```bash
# Compare latest results with baseline without re-running
./scripts/run-regression.sh --compare-only
```

### Scenario 4: Weekly Performance Review

```bash
# Analyze trends from past week
./scripts/analyze-trends.sh

# Look for:
# - Degrading trends (↘)
# - Improving trends (↗)
# - Anomalies in recent runs
```

## 📁 File Structure

```
reports/
├── results.json              # Latest evaluation results
├── baseline.json             # Baseline for comparison
├── history/                  # Historical results
│   ├── results_20260120_103000.json
│   ├── results_20260120_150000.json
│   └── ...
└── report.html               # Latest HTML report
```

## ⚙️ Configuration

### Regression Thresholds

Edit `scripts/run-regression.sh`:

```bash
# Regression thresholds
MAX_PASS_RATE_DROP=5    # Maximum allowed pass rate drop (%)
MAX_FAILURE_INCREASE=2   # Maximum allowed increase in failures
```

Adjust these based on your quality requirements.

## 🔄 CI/CD Integration

### GitHub Actions Workflow

Add to `.github/workflows/regression-tests.yml`:

```yaml
name: Regression Tests

on:
  pull_request:
    paths:
      - 'src/**'
      - 'evals/**'
  schedule:
    - cron: '0 9 * * *'  # Daily at 9am

jobs:
  regression:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Install jq
        run: sudo apt-get install -y jq
      
      - name: Run Regression Tests
        env:
          OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}
        run: |
          cd evals
          chmod +x scripts/*.sh
          ./scripts/run-regression.sh
      
      - name: Upload Results
        if: always()
        uses: actions/upload-artifact@v3
        with:
          name: regression-results
          path: evals/reports/
```

## 📈 Best Practices

### 1. Update Baseline Strategically
- After major improvements
- After intentional behavior changes
- When starting a new development phase
- Not after every run

### 2. Regular Trend Analysis
- Review trends weekly or bi-weekly
- Look for gradual degradation
- Investigate anomalies
- Track improvement initiatives

### 3. Maintain Clean History
- Archive old results periodically
- Keep last 100 runs for analysis
- Export important milestones

```bash
# Archive old results (keep last 100)
cd reports/history
ls -t results_*.json | tail -n +101 | xargs -I {} mv {} archive/
```

### 4. Document Baseline Changes
```bash
# When updating baseline, document why
git add reports/baseline.json
git commit -m "Update baseline: improved button handling (ticket #123)"
```

## 🔍 Troubleshooting

### No Baseline Found

**Error:**
```
⚠️  No baseline found
```

**Solution:**
```bash
./scripts/run-regression.sh --save-baseline
```

### Regression Detected - What Next?

1. **Review the HTML report** for failing tests:
   ```bash
   open reports/report.html
   ```

2. **Check what changed**:
   ```bash
   git diff HEAD~1 HEAD
   ```

3. **Run specific failing tests** to debug
4. **Fix the issues** or update test expectations
5. **Re-run regression tests** to verify fix

### False Positives

If you're getting false positive regressions:
- Adjust thresholds in `run-regression.sh`
- Check for flaky tests
- Ensure deterministic model behavior (temperature=0)
- Use more test runs with `repeat` in config

## 🎯 Advanced Usage

### Compare Multiple Baselines

```bash
# Save different baselines for different scenarios
cp reports/results.json reports/baseline-v1.0.json
cp reports/results.json reports/baseline-gpt4.json
cp reports/results.json reports/baseline-production.json

# Compare manually with jq
jq -s '{"v1.0": .[0].results.stats, "current": .[1].results.stats}' \
  reports/baseline-v1.0.json reports/results.json
```

### Export Trend Data

```bash
# Export history to CSV for external analysis
echo "timestamp,pass_rate,total,passed,failed" > trend-export.csv
for file in reports/history/results_*.json; do
  timestamp=$(basename "$file" | sed 's/results_\(.*\)\.json/\1/')
  jq -r --arg ts "$timestamp" \
    '"\($ts),\((.results.stats.successes/(.results.stats.successes+.results.stats.failures))*100),\(.results.stats.successes+.results.stats.failures),\(.results.stats.successes),\(.results.stats.failures)"' \
    "$file" >> trend-export.csv
done
```

### Automated Slack Notifications

Add to `run-regression.sh` for Slack alerts:

```bash
# At the end of the script, if regression detected:
if [ "$REGRESSION_DETECTED" = true ]; then
    curl -X POST -H 'Content-type: application/json' \
      --data "{\"text\":\"⚠️ Regression detected in Charger AI evals! Pass rate: ${CURRENT_PASS_RATE}%\"}" \
      "$SLACK_WEBHOOK_URL"
fi
```

## 📚 Additional Resources

- [Main README](README.md) - Full evaluation system docs
- [Quick Start Guide](QUICKSTART.md) - Getting started
- [Promptfoo Documentation](https://www.promptfoo.dev/docs/intro/) - Framework reference

## 🆘 Support

If you encounter issues:
1. Check script permissions: `chmod +x scripts/*.sh`
2. Verify jq is installed: `brew install jq`
3. Check baseline exists: `ls -la reports/baseline.json`
4. Review recent history: `ls -la reports/history/`

---

**Last Updated:** January 2026
**Maintained by:** trbo Product Team
