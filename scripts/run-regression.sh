#!/bin/bash
# Charger AI Regression Testing Suite
# Compares current evaluation results against baseline and tracks trends

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
CONFIG_FILE="config/promptfooconfig.yaml"
RESULTS_FILE="reports/results.json"
BASELINE_FILE="reports/baseline.json"
HISTORY_DIR="reports/history"
REPORT_FILE="reports/regression-report.html"

# Regression thresholds
MAX_PASS_RATE_DROP=5    # Maximum allowed pass rate drop (%)
MAX_FAILURE_INCREASE=2   # Maximum allowed increase in failures

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     Charger AI Regression Testing Suite           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
echo ""

# Parse command line arguments
SAVE_BASELINE=false
COMPARE_ONLY=false

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --save-baseline) SAVE_BASELINE=true ;;
        --compare-only) COMPARE_ONLY=true ;;
        --help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --save-baseline   Save current results as new baseline"
            echo "  --compare-only    Only compare with baseline (skip evaluation)"
            echo "  --help           Show this help message"
            echo ""
            exit 0
            ;;
        *) echo "Unknown parameter: $1"; exit 1 ;;
    esac
    shift
done

# Create history directory if it doesn't exist
mkdir -p "$HISTORY_DIR"

# Function to extract metrics from JSON
extract_metrics() {
    local file=$1
    
    if [ ! -f "$file" ]; then
        echo "0 0 0 0.0"
        return
    fi
    
    if ! command -v jq &> /dev/null; then
        echo "0 0 0 0.0"
        return
    fi
    
    local total=$(jq -r '.results.stats.successes + .results.stats.failures' "$file" 2>/dev/null || echo "0")
    local passed=$(jq -r '.results.stats.successes' "$file" 2>/dev/null || echo "0")
    local failed=$(jq -r '.results.stats.failures' "$file" 2>/dev/null || echo "0")
    
    if [ "$total" -gt 0 ]; then
        local pass_rate=$(awk "BEGIN {printf \"%.1f\", ($passed / $total) * 100}")
    else
        local pass_rate="0.0"
    fi
    
    echo "$total $passed $failed $pass_rate"
}

# Run evaluation unless compare-only mode
if [ "$COMPARE_ONLY" = false ]; then
    echo -e "${CYAN}🔄 Running evaluation...${NC}"
    echo ""
    
    # Run the main evaluation script
    ./scripts/run-eval.sh
    
    if [ $? -ne 0 ]; then
        echo -e "${RED}✗ Evaluation failed${NC}"
        exit 1
    fi
    
    echo ""
    echo -e "${GREEN}✓ Evaluation completed${NC}"
    echo ""
    
    # Save timestamped copy to history
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    cp "$RESULTS_FILE" "$HISTORY_DIR/results_${TIMESTAMP}.json"
    echo -e "${BLUE}📁 Results saved to history: results_${TIMESTAMP}.json${NC}"
    echo ""
fi

# Save baseline if requested
if [ "$SAVE_BASELINE" = true ]; then
    echo -e "${YELLOW}💾 Saving new baseline...${NC}"
    cp "$RESULTS_FILE" "$BASELINE_FILE"
    echo -e "${GREEN}✓ Baseline saved${NC}"
    echo ""
    exit 0
fi

# Check if baseline exists
if [ ! -f "$BASELINE_FILE" ]; then
    echo -e "${YELLOW}⚠️  No baseline found${NC}"
    echo ""
    echo "To create a baseline, run:"
    echo -e "${CYAN}  ./scripts/run-regression.sh --save-baseline${NC}"
    echo ""
    exit 0
fi

# Check if jq is available
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}⚠️  jq not installed. Install with: brew install jq${NC}"
    exit 1
fi

# Extract metrics
echo -e "${CYAN}📊 Analyzing regression...${NC}"
echo ""

read BASELINE_TOTAL BASELINE_PASSED BASELINE_FAILED BASELINE_PASS_RATE <<< $(extract_metrics "$BASELINE_FILE")
read CURRENT_TOTAL CURRENT_PASSED CURRENT_FAILED CURRENT_PASS_RATE <<< $(extract_metrics "$RESULTS_FILE")

# Calculate differences
PASS_RATE_DIFF=$(awk "BEGIN {printf \"%.1f\", $CURRENT_PASS_RATE - $BASELINE_PASS_RATE}")
FAILURE_DIFF=$((CURRENT_FAILED - BASELINE_FAILED))

# Display comparison
echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║            Regression Comparison                   ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
echo ""

printf "%-25s %15s %15s %15s\n" "Metric" "Baseline" "Current" "Change"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Total tests
printf "%-25s %15s %15s " "Total Tests" "$BASELINE_TOTAL" "$CURRENT_TOTAL"
if [ "$CURRENT_TOTAL" -eq "$BASELINE_TOTAL" ]; then
    echo -e "${GREEN}✓ Same${NC}"
else
    echo -e "${YELLOW}⚠ Changed${NC}"
fi

# Passed tests
printf "%-25s %15s %15s " "Passed" "$BASELINE_PASSED" "$CURRENT_PASSED"
if [ "$CURRENT_PASSED" -ge "$BASELINE_PASSED" ]; then
    diff=$((CURRENT_PASSED - BASELINE_PASSED))
    if [ $diff -gt 0 ]; then
        echo -e "${GREEN}+${diff}${NC}"
    else
        echo -e "${GREEN}✓ Same${NC}"
    fi
else
    diff=$((BASELINE_PASSED - CURRENT_PASSED))
    echo -e "${RED}-${diff}${NC}"
fi

# Failed tests
printf "%-25s %15s %15s " "Failed" "$BASELINE_FAILED" "$CURRENT_FAILED"
if [ "$CURRENT_FAILED" -le "$BASELINE_FAILED" ]; then
    if [ $FAILURE_DIFF -lt 0 ]; then
        echo -e "${GREEN}${FAILURE_DIFF}${NC}"
    else
        echo -e "${GREEN}✓ Same${NC}"
    fi
else
    echo -e "${RED}+${FAILURE_DIFF}${NC}"
fi

# Pass rate
printf "%-25s %15s %15s " "Pass Rate" "${BASELINE_PASS_RATE}%" "${CURRENT_PASS_RATE}%"
if (( $(echo "$PASS_RATE_DIFF >= 0" | bc -l) )); then
    if (( $(echo "$PASS_RATE_DIFF > 0" | bc -l) )); then
        echo -e "${GREEN}+${PASS_RATE_DIFF}%${NC}"
    else
        echo -e "${GREEN}✓ Same${NC}"
    fi
else
    echo -e "${RED}${PASS_RATE_DIFF}%${NC}"
fi

echo ""

# Regression analysis
REGRESSION_DETECTED=false
REGRESSION_REASONS=()

# Check 1: Pass rate degradation
if (( $(echo "$PASS_RATE_DIFF < -$MAX_PASS_RATE_DROP" | bc -l) )); then
    REGRESSION_DETECTED=true
    REGRESSION_REASONS+=("Pass rate dropped by ${PASS_RATE_DIFF}% (threshold: -${MAX_PASS_RATE_DROP}%)")
fi

# Check 2: Increased failures
if [ $FAILURE_DIFF -gt $MAX_FAILURE_INCREASE ]; then
    REGRESSION_DETECTED=true
    REGRESSION_REASONS+=("Failures increased by ${FAILURE_DIFF} (threshold: ${MAX_FAILURE_INCREASE})")
fi

# Check 3: New failures in previously passing tests
NEW_FAILURES=$(jq -r '
  [.results.results[] | 
   select(.success == false) | 
   .vars.id // .description] | 
  unique[]
' "$RESULTS_FILE" 2>/dev/null || echo "")

if [ -n "$NEW_FAILURES" ] && [ "$CURRENT_FAILED" -gt "$BASELINE_FAILED" ]; then
    REGRESSION_DETECTED=true
    REGRESSION_REASONS+=("New test failures detected")
fi

# Display verdict
echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              Regression Analysis                   ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
echo ""

if [ "$REGRESSION_DETECTED" = true ]; then
    echo -e "${RED}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║   ⚠️  REGRESSION DETECTED! ⚠️                       ║${NC}"
    echo -e "${RED}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${YELLOW}Issues found:${NC}"
    for reason in "${REGRESSION_REASONS[@]}"; do
        echo -e "  ${RED}✗${NC} $reason"
    done
    echo ""
    
    # Show failing tests
    if [ -n "$NEW_FAILURES" ]; then
        echo -e "${YELLOW}Failing tests:${NC}"
        echo "$NEW_FAILURES" | while read -r test; do
            echo -e "  ${RED}•${NC} $test"
        done
        echo ""
    fi
    
    echo -e "${YELLOW}Review the detailed report:${NC}"
    echo "  file://$PWD/$RESULTS_FILE"
    echo ""
    
    exit 1
else
    echo -e "${GREEN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║   ✓ NO REGRESSION DETECTED ✓                      ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if (( $(echo "$PASS_RATE_DIFF > 0" | bc -l) )); then
        echo -e "${GREEN}🎉 Performance improved by ${PASS_RATE_DIFF}%!${NC}"
        echo ""
    fi
    
    exit 0
fi
