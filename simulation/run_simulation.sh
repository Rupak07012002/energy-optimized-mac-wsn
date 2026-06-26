#!/bin/bash
# =============================================================================
# run_simulation.sh
# P112 – One-click NS-2 simulation runner
# =============================================================================

set -e

echo "=============================================="
echo "  P112: Energy Optimized MAC Scheme for WSN  "
echo "=============================================="
echo ""

# Check NS-2 is available
if ! command -v ns &> /dev/null; then
    echo "ERROR: 'ns' command not found."
    echo "Please install NS-2 and add it to your PATH."
    echo "See SETUP.md for installation instructions."
    exit 1
fi

# Create output directory
mkdir -p output

echo "Running NS-2 simulation..."
echo "TCL Script   : wsn_simulation.tcl"
echo "Output Dir   : output/"
echo ""

# Run simulation
ns wsn_simulation.tcl

echo ""
echo "Simulation finished."
echo ""
echo "Output files:"
echo "  - output/wsn_trace.tr      (trace file for analysis)"
echo "  - output/wsn_animation.nam (NAM animation file)"
echo ""
echo "Next steps:"
echo "  1. Analyze results : cd ../scripts && ./analyze_energy.sh ../simulation/output/wsn_trace.tr"
echo "  2. Plot graphs     : python3 ../scripts/plot_results.py"
echo "  3. View animation  : nam output/wsn_animation.nam"
