# 🚀 Quick Start Guide

Get up and running with Charger AI evaluation in 5 minutes.

## Step 1: Install Prerequisites

```bash
# Check Node.js (required)
node --version
# If not installed: https://nodejs.org/

# Install jq (for parsing results)
brew install jq  # macOS
# OR
sudo apt-get install jq  # Linux
```

## Step 2: Set API Key

```bash
# Export your OpenAI API key
export OPENAI_API_KEY="sk-your-key-here"

# Or add to ~/.zshrc or ~/.bashrc for persistence:
echo 'export OPENAI_API_KEY="sk-your-key-here"' >> ~/.zshrc
source ~/.zshrc
```

## Step 3: Run Your First Evaluation

```bash
# Navigate to scripts
cd evals/scripts

# Run evaluation
./run-eval.sh
```

You should see:
```
========================================
   Charger AI Evaluation System
========================================

📋 Running evaluations...
[Progress...]

✓ Evaluation completed

📊 Calculating metrics...

Results Summary:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total Tests:     31
Passed:          31
Failed:          0
Pass Rate:       100.0%
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Step 4: View Results

```bash
# Open HTML report (best for visual review)
open ../reports/report.html

# Or view JSON (for programmatic access)
cat ../reports/results.json | jq
```

## Step 5: Add Your First Test

1. **Edit test cases:**
   ```bash
   code test-cases/test-cases.yaml
   ```

2. **Add a new test:**
   ```yaml
   - id: my-first-test
     description: My custom test
     vars:
       prompt: "Create a success button labeled Save"
     validation_type: schema_only
     assert:
       - type: is-json
       - type: is-json
         value: file://../schemas/charger-ai-schema.json
   ```

3. **Run again:**
   ```bash
   ./run-eval.sh
   ```

## Next Steps

- 📖 Read the full [README.md](README.md)
- 🎯 Understand [validation layers](README.md#-validation-layers)
- ➕ Learn to [add more test cases](README.md#-adding-new-test-cases)
- 🔄 Set up [CI/CD integration](README.md#-cicd-integration)

## Troubleshooting

**Error: "npx: command not found"**
→ Install Node.js: https://nodejs.org/

**Error: "API key not found"**
→ Set your key: `export OPENAI_API_KEY="sk-..."`

**Tests failing?**
→ Check the HTML report for details: `open ../reports/report.html`

## Need Help?

- Check [README.md](README.md) for detailed docs
- Review [Promptfoo docs](https://www.promptfoo.dev/docs/intro/)
- Contact the development team

---

**🎉 You're all set! Start building quality into Charger AI.**
