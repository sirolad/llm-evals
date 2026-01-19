# Quick Example: Using Golden Files

## The Problem
You want to ensure Charger AI always generates the same high-quality output for "Create a primary button labeled Submit"

## The Solution: Golden Files

### Step 1: Your Golden File (`golden/button-basic-001.json`)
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

### Step 2: Your Test Case (`test-cases.yaml`)
```yaml
- id: button-ground-truth-001
  vars:
    prompt: "Create a primary button labeled Submit"
  assert:
    - type: is-json
    
    # This compares AI output against the golden file
    - type: similar
      value: file://golden/button-basic-001.json
      threshold: 0.9  # Must be 90% similar
```

### Step 3: What Happens

**When you run the evaluation:**
1. Charger AI receives: "Create a primary button labeled Submit"
2. Charger AI generates output (e.g., JSON)
3. Promptfoo compares output with `golden/button-basic-001.json`
4. Calculates similarity score

**If output matches golden file (≥90%):** ✅ TEST PASSES
**If output differs from golden file (<90%):** ❌ TEST FAILS

### Example Results

**✅ This would PASS (95% similar):**
```json
{
  "componentType": "button",
  "properties": {
    "label": "Submit",
    "variant": "primary",
    "type": "submit",
    "id": "submit-btn"  // Extra field OK
  }
}
```

**❌ This would FAIL (50% similar):**
```json
{
  "componentType": "button",
  "properties": {
    "label": "Click Me",  // Wrong label
    "variant": "secondary"  // Wrong variant
  }
}
```

## Why This Matters

### Before Golden Files:
- ❓ "Is this output good?" → Subjective judgment
- 😰 Changes might break things silently
- 🤷 Hard to define "correct"

### With Golden Files:
- ✅ "Does this match our standard?" → Objective comparison
- 🔔 Changes that break quality are caught immediately
- 📏 "Correct" is clearly defined

## See Full Guide

Read `GOLDEN_FILES_GUIDE.md` for:
- Multiple comparison methods
- How to create golden files
- Advanced examples
- Troubleshooting tips
