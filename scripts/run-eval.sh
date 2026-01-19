#!/bin/bash
# Charger AI Evaluation Script
# This script runs the evaluation suite and enforces quality gates

set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
CONFIG_FILE="../config/promptfooconfig.yaml"
RESULTS_FILE="../reports/results.json"
REPORT_FILE="../reports/report.html"

# Quality gate thresholds
MIN_PASS_RATE=95        # Minimum 95% pass rate
MIN_SCHEMA_RATE=100     # 100% schema compliance required
MIN_SEMANTIC_RATE=80    # Minimum 80% semantic accuracy

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Charger AI Evaluation System${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if promptfoo is available
if ! command -v npx &> /dev/null; then
    echo -e "${RED}Error: npx (Node.js) is not installed${NC}"
    echo "Please install Node.js from https://nodejs.org/"
    exit 1
fi

# Check if required directories exist
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}Error: Configuration file not found: $CONFIG_FILE${NC}"
    exit 1
fi

echo -e "${BLUE}📋 Running evaluations...${NC}"
echo ""

# Run the evaluation
npx promptfoo@latest eval \
  -c "$CONFIG_FILE" \
  -o "$RESULTS_FILE" \
  -o "$REPORT_FILE" \
  --no-progress-bar

echo ""
echo -e "${GREEN}✓ Evaluation completed${NC}"
echo ""

# Check if results file exists
if [ ! -f "$RESULTS_FILE" ]; then
    echo -e "${RED}Error: Results file not generated${NC}"
    exit 1
fi

# Check if jq is available for JSON parsing
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Warning: jq not installed. Cannot parse detailed results.${NC}"
    echo -e "${YELLOW}Install jq to enable quality gate checks: brew install jq${NC}"
    echo ""
    echo -e "${BLUE}Results saved to:${NC}"
    echo "  - JSON: $RESULTS_FILE"
    echo "  - HTML: $REPORT_FILE"
    exit 0
fi

# Parse results and calculate metrics
echo -e "${BLUE}📊 Calculating metrics...${NC}"
echo ""

# Extract statistics
TOTAL_TESTS=$(jq -r '.results.stats.successes + .results.stats.failures' "$RESULTS_FILE" 2>/dev/null || echo "0")
PASSED=$(jq -r '.results.stats.successes' "$RESULTS_FILE" 2>/dev/null || echo "0")
FAILED=$(jq -r '.results.stats.failures' "$RESULTS_FILE" 2>/dev/null || echo "0")

# Calculate pass rate
if [ "$TOTAL_TESTS" -gt 0 ]; then
    PASS_RATE=$(awk "BEGIN {printf \"%.1f\", ($PASSED / $TOTAL_TESTS) * 100}")
else
    PASS_RATE="0.0"
fi

# Display results
echo -e "${BLUE}Results Summary:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "Total Tests:     ${BLUE}$TOTAL_TESTS${NC}"
echo -e "Passed:          ${GREEN}$PASSED${NC}"
echo -e "Failed:          ${RED}$FAILED${NC}"
echo -e "Pass Rate:       ${BLUE}${PASS_RATE}%${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Display report locations
echo -e "${BLUE}📄 Reports generated:${NC}"
echo "  - JSON Report: $RESULTS_FILE"
echo "  - HTML Report: $REPORT_FILE"
echo ""

# Quality Gate Checks
echo -e "${BLUE}🚦 Quality Gate Checks:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

GATE_FAILED=0

# Check 1: Overall pass rate
if (( $(echo "$PASS_RATE >= $MIN_PASS_RATE" | bc -l) )); then
    echo -e "${GREEN}✓${NC} Pass Rate: ${PASS_RATE}% (threshold: ${MIN_PASS_RATE}%)"
else
    echo -e "${RED}✗${NC} Pass Rate: ${PASS_RATE}% (threshold: ${MIN_PASS_RATE}%)"
    GATE_FAILED=1
fi

# Check 2: No failures allowed for critical tests
if [ "$FAILED" -eq 0 ]; then
    echo -e "${GREEN}✓${NC} No test failures"
else
    echo -e "${YELLOW}⚠${NC}  $FAILED test(s) failed"
    GATE_FAILED=1
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Final verdict
if [ $GATE_FAILED -eq 0 ]; then
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║   ✓ ALL QUALITY GATES PASSED! ✓       ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    exit 0
else
    echo -e "${RED}╔════════════════════════════════════════╗${NC}"
    echo -e "${RED}║   ✗ QUALITY GATES FAILED! ✗            ║${NC}"
    echo -e "${RED}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${YELLOW}Please review the HTML report for details:${NC}"
    echo "  file://$PWD/$REPORT_FILE"
    echo ""
    exit 1
fi
