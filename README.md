# Charger AI Evaluation System

Automated quality assurance and evaluation framework for Charger AI JSON outputs.

## 📋 Overview

This evaluation system ensures consistent quality of Charger AI by:
- ✅ Validating JSON syntax (Layer 1)
- ✅ Enforcing schema compliance (Layer 2)
- ✅ Evaluating semantic correctness (Layer 3)
- 📊 Tracking metrics and catching regressions
- 🚦 Enforcing quality gates in CI/CD

## 🏗️ Architecture

```
evals/
├── config/
│   └── promptfooconfig.yaml      # Main configuration
├── test-cases/
│   └── test-cases.yaml            # Test definitions (31 tests)
├── schemas/
│   └── charger-ai-schema.json     # JSON Schema for validation
├── golden/
│   ├── button-basic-001.json      # Ground truth examples
│   ├── form-ground-truth-001.json
│   └── navigation-001.json
├── scripts/
│   └── run-eval.sh                # Evaluation runner
└── reports/                        # Generated reports (gitignored)
    ├── results.json
    └── report.html
```

## 🚀 Quick Start

### Prerequisites

1. **Node.js** (v18 or higher)
   ```bash
   # Check if installed
   node --version
   
   # Install from https://nodejs.org/ if needed
   ```

2. **jq** (for JSON parsing in scripts)
   ```bash
   # macOS
   brew install jq
   
   # Linux
   sudo apt-get install jq
   ```

3. **OpenAI API Key** (for LLM-as-judge evaluations)
   ```bash
   export OPENAI_API_KEY="your-api-key-here"
   ```

### Running Evaluations

```bash
# Navigate to scripts directory
cd evals/scripts

# Run evaluation
./run-eval.sh
```

The script will:
1. Run all 31 test cases
2. Generate JSON and HTML reports
3. Check quality gates
4. Display results summary

### Viewing Results

After running evaluations:

**HTML Report (Recommended):**
```bash
open ../reports/report.html
```

**JSON Results:**
```bash
cat ../reports/results.json | jq
```

## 📝 Test Case Structure

### Distribution (31 Total Tests)

- **60% Typical Use Cases (18 tests)**
  - Buttons (primary, secondary, disabled, danger)
  - Forms (login, contact, search)
  - Text elements (headings, paragraphs, labels)
  - Input fields (text, email, password, number)
  - Containers & lists

- **25% Edge Cases (8 tests)**
  - Deeply nested structures
  - Multi-step forms
  - Conditional rendering
  - Complex navigation
  - Accessibility features

- **15% Adversarial Inputs (5 tests)**
  - Ambiguous prompts
  - Conflicting requirements
  - Missing information
  - Verbose prompts
  - Typos

### Example Test Case

```yaml
- id: button-basic-001
  description: Basic primary submit button
  vars:
    prompt: "Create a primary button labeled Submit"
  validation_type: schema_only
  assert:
    - type: is-json
    - type: is-json
      value: file://../schemas/charger-ai-schema.json
```

## 🔧 Configuration

### Promptfoo Config (`config/promptfooconfig.yaml`)

Key settings to customize:

```yaml
providers:
  - id: openai:gpt-4  # Change to your Charger AI endpoint
    config:
      temperature: 0.5
      max_tokens: 2000

evaluateOptions:
  provider: openai:gpt-4  # LLM for rubric evaluation
  temperature: 0
```

### Quality Gate Thresholds (`scripts/run-eval.sh`)

```bash
MIN_PASS_RATE=95        # Minimum 95% pass rate
MIN_SCHEMA_RATE=100     # 100% schema compliance
MIN_SEMANTIC_RATE=80    # 80% semantic accuracy
```

## ➕ Adding New Test Cases

### For Product Team (No Code Required)

1. **Edit test cases file:**
   ```bash
   # Open in your editor
   open evals/test-cases/test-cases.yaml
   ```

2. **Add a new test:**
   ```yaml
   - id: your-test-id
     description: What this test validates
     vars:
       prompt: "Your prompt to Charger AI"
     validation_type: schema_only  # or ground_truth or rubric
     assert:
       - type: is-json
       - type: is-json
         value: file://../schemas/charger-ai-schema.json
   ```

3. **For ground truth tests, add golden file:**
   ```bash
   # Create JSON file matching your test ID
   evals/golden/your-test-id.json
   ```

4. **Run evaluation to verify:**
   ```bash
   cd evals/scripts
   ./run-eval.sh
   ```

### Validation Types

**`schema_only`** - Validates JSON syntax and schema compliance only
```yaml
validation_type: schema_only
assert:
  - type: is-json
  - type: is-json
    value: file://../schemas/charger-ai-schema.json
```

**`ground_truth`** - Compares output to a golden example
```yaml
validation_type: ground_truth
assert:
  - type: is-json
  - type: similar
    value: file://golden/your-file.json
    threshold: 0.85
```

**`rubric`** - Uses LLM-as-judge for semantic evaluation
```yaml
validation_type: rubric
assert:
  - type: is-json
  - type: llm-rubric
    value: |
      Criteria for semantic correctness
      Multiple lines of rubric description
    threshold: 0.6  # 0-5 scale, pass if >= 3
```

## 🎯 Validation Layers

### Layer 1: Syntax Validation
**Purpose:** Ensure output is valid, parseable JSON  
**Implementation:** `is-json` assertion  
**Result:** Hard fail on syntax errors

### Layer 2: Schema Validation
**Purpose:** Ensure output matches defined structure  
**Implementation:** `is-json` with schema file  
**Result:** Hard fail on schema violations  
**Checks:**
- Required fields present
- Correct data types
- Valid enum values
- Proper nesting structure

### Layer 3: Semantic Validation
**Purpose:** Ensure output matches user intent  
**Implementation:** `llm-rubric` assertion  
**Result:** Score 0-5, pass if >= threshold  
**When used:** Only for tests marked `validation_type: rubric`

## 📊 Understanding Reports

### JSON Report Structure

```json
{
  "results": {
    "stats": {
      "successes": 28,
      "failures": 3,
      "total": 31
    }
  }
}
```

### Metrics Tracked

- **Total Pass Rate**: Overall percentage of passing tests
- **Schema Compliance Rate**: Tests passing schema validation
- **Semantic Accuracy Rate**: Tests passing rubric evaluation
- **Failed Tests**: Detailed breakdown of failures

## 🔄 CI/CD Integration

### GitHub Actions

The workflow automatically runs on:
- Pull requests modifying `evals/**`
- Pushes to `main` branch
- Manual trigger via workflow_dispatch

**Setup Required:**

1. Add OpenAI API key to GitHub Secrets:
   - Go to: Repository → Settings → Secrets → Actions
   - Add secret: `OPENAI_API_KEY`

2. The workflow will:
   - Run all evaluations
   - Generate reports
   - Comment results on PRs
   - Fail the build if quality gates aren't met

### Running Locally Before Push

```bash
# Always run evaluations locally first
cd evals/scripts
./run-eval.sh

# Fix any failures before committing
```

## 🛠️ Troubleshooting

### "Command not found: npx"
**Solution:** Install Node.js from https://nodejs.org/

### "jq: command not found"
**Solution:** 
```bash
# macOS
brew install jq

# Linux
sudo apt-get install jq
```

### "API key not found"
**Solution:** Export your OpenAI API key:
```bash
export OPENAI_API_KEY="sk-..."
```

### Tests failing unexpectedly
**Check:**
1. Schema is up-to-date with Charger AI output format
2. Golden files match current expected output
3. Prompts are clear and unambiguous
4. Provider configuration is correct

### Slow evaluation runs
**Solutions:**
- Increase `maxConcurrency` in config (default: 4)
- Enable caching (already enabled by default)
- Reduce number of tests for quick iterations

## 🔐 Security Notes

- Never commit API keys to the repository
- Use environment variables or GitHub Secrets
- Review `.gitignore` to ensure reports/ is excluded
- Golden files should not contain sensitive data

## 📈 Metrics Dashboard (Future)

Future enhancements could include:
- Historical trend tracking
- Pass rate over time graphs
- Performance regression detection
- Cost tracking per evaluation run

## 🤝 Contributing

### For Product Team
- Add/modify test cases in `test-cases.yaml`
- Update golden files in `golden/`
- Document new test scenarios

### For Developers
- Modify schema in `schemas/charger-ai-schema.json`
- Update evaluation scripts in `scripts/`
- Enhance CI/CD workflows
- Add custom assertions

## 📚 Additional Resources

- [Promptfoo Documentation](https://www.promptfoo.dev/docs/intro/)
- [JSON Schema Reference](https://json-schema.org/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)

## 🆘 Support

For issues or questions:
1. Check this README
2. Review Promptfoo documentation
3. Check the generated HTML reports for details
4. Contact the development team

---

**Version:** 1.0.0  
**Last Updated:** January 2026  
**Maintained by:** trbo Product Team
