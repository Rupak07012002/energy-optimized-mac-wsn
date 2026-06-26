#!/bin/bash
# =============================================================================
# analyze_energy.sh
# P112 – WSN Energy & Performance Analysis from NS-2 Trace
# =============================================================================

TRACE_FILE="${1:-../simulation/output/wsn_trace.tr}"

if [ ! -f "$TRACE_FILE" ]; then
    echo "ERROR: Trace file not found: $TRACE_FILE"
    echo "Usage: ./analyze_energy.sh <path-to-trace-file>"
    echo ""
    echo "Run the simulation first:"
    echo "  cd ../simulation && ./run_simulation.sh"
    exit 1
fi

echo "=============================================="
echo "  P112: WSN Performance Analysis             "
echo "  Trace: $TRACE_FILE"
echo "=============================================="
echo ""

# Run AWK parser for PDR and delay
awk -f parse_trace.awk "$TRACE_FILE"

# Additional energy-related stats using grep + awk
echo "--- Drop Analysis ---"
echo "Drops by reason:"
grep "^d" "$TRACE_FILE" | awk '{print $NF}' | sort | uniq -c | sort -rn

echo ""
echo "--- Time-based Packet Stats ---"
echo "Packets per 10s window:"
grep "^r" "$TRACE_FILE" | awk '{
    window = int($2 / 10) * 10
    count[window]++
}
END {
    for (w in count)
        printf "  t=%3ds-%3ds : %d packets received\n", w, w+10, count[w]
}' | sort

echo ""
echo "Done. Run: python3 plot_results.py  — to generate graphs."
