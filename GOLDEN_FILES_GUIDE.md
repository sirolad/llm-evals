# Golden Files Guide - Ground Truth Validation

## 📖 What Are Golden Files?

Golden files (also called "ground truth" or "reference" files) are **example outputs that represent the ideal, correct response** from Charger AI for a given prompt. They serve as a benchmark to compare actual AI outputs against.

## 🎯 Why Use Golden Files?

### 1. **Regression Detection**
If Charger AI previously generated perfect output for a prompt, golden files help ensure it continues to do so after:
- Prompt changes
- Model updates
- System modifications

### 2. **Quality Standards**
Golden files establish what "good" looks like:
- Correct structure
- Proper field values
- Expected component hierarchy

### 3. **Objective Comparison**
Rather than subjective evaluation, you can mathematically compare:
- Exact field matches
- Structural similarity
- Semantic equivalence

## 📁 Your Golden Files

### Current Files
```
evals/golden/
├── button-basic-001.json           # Perfect button output
├── form-ground-truth-001.json      # Perfect login form
└── navigation-001.json             # Perfect navigation menu
```

### Example: button-basic-001.json
```json
{
  "componentType": "button",
  "properties": {
    "label": "Submit",
    "variant": "primary",
    "type": "submit"
  }
}
```

This represents the **ideal output** when a user asks: "Create a primary button labeled Submit"

## 🔧 How to Use Golden Files

### Method 1: Promptfoo's `similar` Assertion (Recommended)

**In test-cases.yaml:**
```yaml
- id: button-ground-truth-test
  vars:
    prompt: "Create a primary button labeled Submit"
  assert:
    - type: is-json
    
    # Compare with golden file (allows minor differences)
    - type: similar
      value: file://golden/button-basic-001.json
      threshold: 0.9  # 90% similarity required
```

**How it works:**
- Loads the golden file
- Compares AI output with golden content
- Calculates similarity score (0.0 to 1.0)
- Passes if score ≥ threshold

**Threshold Guide:**
- `1.0` = Exact match required
- `0.9` = 90% similar (allows minor variations)
- `0.8` = 80% similar (more lenient)
- `0.7` = 70% similar (allows significant differences)

### Method 2: JavaScript Comparison

**For exact matching:**
```yaml
- id: button-exact-match
  vars:
    prompt: "Create a primary button labeled Submit"
  assert:
    - type: javascript
      value: |
        const fs = require('fs');
        const golden = JSON.parse(fs.readFileSync('golden/button-basic-001.json', 'utf8'));
        const actual = JSON.parse(output);
        JSON.stringify(golden) === JSON.stringify(actual);
```

**For field-by-field comparison:**
```yaml
- id: button-field-check
  vars:
    prompt: "Create a primary button labeled Submit"
  assert:
    - type: javascript
      value: |
        const fs = require('fs');
        const golden = JSON.parse(fs.readFileSync('golden/button-basic-001.json', 'utf8'));
        const actual = JSON.parse(output);
        
        // Check each important field
        return actual.componentType === golden.componentType &&
               actual.properties.label === golden.properties.label &&
               actual.properties.variant === golden.properties.variant;
```

### Method 3: Using `contains-json` Assertion

**Check if output contains key parts of golden:**
```yaml
- id: form-contains-check
  vars:
    prompt: "Create a login form with email and password fields"
  assert:
    - type: is-json
    
    # Check if output contains these fields (from golden)
    - type: contains-json
      value:
        componentType: "form"
        children:
          - componentType: "input"
            properties:
              type: "email"
```

## 📝 Creating Golden Files

### Step 1: Generate Output
Run Charger AI with your prompt and review the output:
```bash
# Test your prompt manually first
cd evals/scripts
./run-eval.sh
```

### Step 2: Review and Validate
Check if the output is:
- ✅ Structurally correct
- ✅ Semantically accurate
- ✅ Meets all requirements
- ✅ Uses proper field names/types

### Step 3: Save as Golden File
If output is perfect, save it:
```bash
# Copy the good output
cat reports/results.json | jq '.results.table[0].outputs[0].output' > golden/my-new-test.json

# Or create manually
cat > golden/my-new-test.json << 'EOF'
{
  "componentType": "button",
  "properties": {
    "label": "Save",
    "variant": "success"
  }
}
EOF
```

### Step 4: Create Test Using Golden File
Add to `test-cases.yaml`:
```yaml
- id: my-new-test
  vars:
    prompt: "Create a success button labeled Save"
  assert:
    - type: is-json
    - type: similar
      value: file://golden/my-new-test.json
      threshold: 0.85
```

## 🎨 Golden File Best Practices

### ✅ DO:
- **Use for stable, well-defined outputs**
  - Basic components (buttons, inputs, forms)
  - Standard patterns that rarely change
  
- **Keep files minimal**
  - Only required fields
  - Clear, readable formatting
  
- **Version control them**
  - Commit golden files to git
  - Track changes over time
  
- **Update when standards change**
  - If schema evolves, update goldens
  - Document why changes were made

### ❌ DON'T:
- **Use for dynamic content**
  - Timestamps, IDs, random values
  - User-specific data
  
- **Make them too strict**
  - Allow reasonable variations
  - Use thresholds < 1.0 when appropriate
  
- **Create too many**
  - Focus on key test cases
  - Not every test needs a golden file

## 🔍 Real-World Example

### Scenario: Login Form Testing

**Golden File:** `golden/form-ground-truth-001.json`
```json
{
  "componentType": "form",
  "properties": {
    "id": "login-form"
  },
  "children": [
    {
      "componentType": "input",
      "properties": {
        "label": "Email",
        "type": "email",
        "required": true,
        "placeholder": "Enter your email"
      }
    },
    {
      "componentType": "input",
      "properties": {
        "label": "Password",
        "type": "password",
        "required": true,
        "placeholder": "Enter your password"
      }
    },
    {
      "componentType": "button",
      "properties": {
        "label": "Login",
        "variant": "primary",
        "type": "submit"
      }
    }
  ]
}
```

**Test Configuration:**
```yaml
- id: form-ground-truth-001
  description: "Login form should match golden standard"
  vars:
    prompt: "Create a login form with email and password fields"
  validation_type: ground_truth
  assert:
    # Layer 1: Syntax
    - type: is-json
    
    # Layer 2: Schema compliance
    - type: is-json
      value: file://schemas/charger-ai-schema.json
    
    # Layer 3: Ground truth comparison
    - type: similar
      value: file://golden/form-ground-truth-001.json
      threshold: 0.85  # Allow some variation
    
    # Additional structural checks
    - type: javascript
      value: |
        const output_json = JSON.parse(output);
        // Must be a form with at least 2 children
        output_json.componentType === 'form' && 
        output_json.children && 
        output_json.children.length >= 2
```

**What This Tests:**
1. ✅ Valid JSON syntax
2. ✅ Matches schema requirements
3. ✅ 85% similar to golden file (allows minor differences)
4. ✅ Has correct structure (form with 2+ children)

## 📊 When Golden Files Pass/Fail

### ✅ PASS Examples:
```json
// Original golden
{"componentType": "button", "properties": {"label": "Submit", "variant": "primary"}}

// These would PASS with threshold 0.85:
{"componentType": "button", "properties": {"label": "Submit", "variant": "primary"}}  // Exact
{"componentType": "button", "properties": {"label": "Submit", "variant": "primary", "id": "btn-1"}}  // Extra field
{"componentType": "button", "properties": {"label": "Submit", "variant": "primary", "disabled": false}}  // Extra optional field
```

### ❌ FAIL Examples:
```json
// These would FAIL:
{"componentType": "input", "properties": {"label": "Submit"}}  // Wrong type
{"componentType": "button", "properties": {"label": "Click"}}  // Wrong label
{"componentType": "button"}  // Missing required properties
```

## 🚀 Quick Start: Using Your Golden Files

### 1. Run Test with Golden File
```bash
cd evals
npx promptfoo@latest eval -c config/promptfooconfig.yaml
```

### 2. View Results
```bash
open reports/report.html
```

### 3. Check Golden File Comparisons
Look for tests marked `ground_truth` in the report:
- 🟢 Green = Output matches golden (within threshold)
- 🔴 Red = Output differs from golden
- Click on failed tests to see differences

## 🛠️ Troubleshooting

### Issue: Test fails but output looks correct
**Solution:** Lower the threshold
```yaml
threshold: 0.75  # Was 0.9, now more lenient
```

### Issue: Golden file is outdated
**Solution:** Update the golden file
```bash
# Generate new output
cd evals/scripts
./run-eval.sh

# If new output is correct, update golden
cp reports/new-output.json golden/my-test.json
```

### Issue: Want to see exact differences
**Solution:** Use JavaScript assertion with detailed logging
```yaml
- type: javascript
  value: |
    const golden = {...};
    const actual = JSON.parse(output);
    
    // Log differences
    console.log('Golden:', JSON.stringify(golden, null, 2));
    console.log('Actual:', JSON.stringify(actual, null, 2));
    
    return JSON.stringify(golden) === JSON.stringify(actual);
```

## 📚 Summary

**Golden files are:**
- ✅ Reference examples of perfect output
- ✅ Used for regression testing
- ✅ Compared using similarity thresholds
- ✅ Stored in `evals/golden/` directory

**To use them:**
1. Create golden file with ideal output
2. Add test with `similar` or `javascript` assertion
3. Set appropriate threshold (0.8-0.95 typical)
4. Run evaluation
5. Review any failures and adjust

**Your golden files are ready to use - just need to configure tests to reference them!**

---

**Next Step:** Update `test-cases.yaml` to use the golden files for ground truth validation.
