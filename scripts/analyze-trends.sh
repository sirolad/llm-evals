#!/bin/bash
# Charger AI Trend Analysis
# Analyzes historical evaluation results to identify performance trends

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

HISTORY_DIR="reports/history"

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║          Charger AI Trend Analysis                 ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if history directory exists
if [ ! -d "$HISTORY_DIR" ]; then
    echo -e "${YELLOW}⚠️  No history found. Run evaluations first.${NC}"
    exit 0
fi

# Check if jq is available
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}⚠️  jq not installed. Install with: brew install jq${NC}"
    exit 1
fi

# Count historical results
RESULT_COUNT=$(find "$HISTORY_DIR" -name "results_*.json" | wc -l | tr -d ' ')

if [ "$RESULT_COUNT" -eq 0 ]; then
    echo -e "${YELLOW}⚠️  No historical results found${NC}"
    echo ""
    echo "Run evaluations to build history:"
    echo -e "${CYAN}  ./scripts/run-regression.sh${NC}"
    exit 0
fi

echo -e "${CYAN}📊 Analyzing ${RESULT_COUNT} historical results...${NC}"
echo ""

# Create temporary CSV for analysis
TEMP_CSV=$(mktemp)

echo "timestamp,total,passed,failed,pass_rate" > "$TEMP_CSV"

# Extract data from each result file
for file in $(find "$HISTORY_DIR" -name "results_*.json" | sort); do
    filename=$(basename "$file")
    timestamp=$(echo "$filename" | sed 's/results_\(.*\)\.json/\1/')
    
    total=$(jq -r '.results.stats.successes + .results.stats.failures' "$file" 2>/dev/null || echo "0")
    passed=$(jq -r '.results.stats.successes' "$file" 2>/dev/null || echo "0")
    failed=$(jq -r '.results.stats.failures' "$file" 2>/dev/null || echo "0")
    
    if [ "$total" -gt 0 ]; then
        pass_rate=$(awk "BEGIN {printf \"%.1f\", ($passed / $total) * 100}")
    else
        pass_rate="0.0"
    fi
    
    echo "$timestamp,$total,$passed,$failed,$pass_rate" >> "$TEMP_CSV"
done

# Calculate statistics
echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║            Historical Performance                  ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
echo ""

# Get first and last entries
FIRST_LINE=$(sed -n '2p' "$TEMP_CSV")
LAST_LINE=$(tail -n 1 "$TEMP_CSV")

FIRST_PASS_RATE=$(echo "$FIRST_LINE" | cut -d',' -f5)
LAST_PASS_RATE=$(echo "$LAST_LINE" | cut -d',' -f5)

TREND_DIFF=$(awk "BEGIN {printf \"%.1f\", $LAST_PASS_RATE - $FIRST_PASS_RATE}")

# Calculate average, min, max
AVG_PASS_RATE=$(awk -F',' 'NR>1 {sum+=$5; count++} END {printf "%.1f", sum/count}' "$TEMP_CSV")
MIN_PASS_RATE=$(awk -F',' 'NR>1 {if(min==""){min=$5}; if($5<min){min=$5}} END {print min}' "$TEMP_CSV")
MAX_PASS_RATE=$(awk -F',' 'NR>1 {if(max==""){max=$5}; if($5>max){max=$5}} END {print max}' "$TEMP_CSV")

# Display statistics
printf "%-25s %15s\n" "Metric" "Value"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
printf "%-25s %15s\n" "Total Runs" "$RESULT_COUNT"
printf "%-25s %15s\n" "Average Pass Rate" "${AVG_PASS_RATE}%"
printf "%-25s %15s\n" "Best Pass Rate" "${MAX_PASS_RATE}%"
printf "%-25s %15s\n" "Worst Pass Rate" "${MIN_PASS_RATE}%"
printf "%-25s %15s\n" "First Run" "${FIRST_PASS_RATE}%"
printf "%-25s %15s\n" "Latest Run" "${LAST_PASS_RATE}%"

echo ""
echo -e "${BLUE}Trend:${NC}"
if (( $(echo "$TREND_DIFF > 0" | bc -l) )); then
    echo -e "  ${GREEN}↗ Improving (+${TREND_DIFF}%)${NC}"
elif (( $(echo "$TREND_DIFF < 0" | bc -l) )); then
    echo -e "  ${RED}↘ Degrading (${TREND_DIFF}%)${NC}"
else
    echo -e "  ${YELLOW}→ Stable${NC}"
fi

echo ""

# Show recent runs
echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              Recent Runs (Last 10)                 ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
echo ""

printf "%-20s %10s %10s %10s %12s\n" "Timestamp" "Total" "Passed" "Failed" "Pass Rate"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

tail -n 10 "$TEMP_CSV" | while IFS=',' read -r timestamp total passed failed pass_rate; do
    if [ "$timestamp" = "timestamp" ]; then continue; fi
    
    # Format timestamp
    formatted_ts=$(echo "$timestamp" | sed 's/\([0-9]\{4\}\)\([0-9]\{2\}\)\([0-9]\{2\}\)_\([0-9]\{2\}\)\([0-9]\{2\}\)\([0-9]\{2\}\)/\1-\2-\3 \4:\5:\6/')
    
    # Color code pass rate
    if (( $(echo "$pass_rate >= 95" | bc -l) )); then
        pass_rate_display="${GREEN}${pass_rate}%${NC}"
    elif (( $(echo "$pass_rate >= 80" | bc -l) )); then
        pass_rate_display="${YELLOW}${pass_rate}%${NC}"
    else
        pass_rate_display="${RED}${pass_rate}%${NC}"
    fi
    
    printf "%-20s %10s %10s %10s " "$formatted_ts" "$total" "$passed" "$failed"
    echo -e "$pass_rate_display"
done

echo ""

# Cleanup
rm "$TEMP_CSV"

echo -e "${CYAN}💡 Tip: Run './scripts/run-regression.sh' to add more data points${NC}"
echo ""
