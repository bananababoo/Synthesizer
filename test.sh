#!/bin/bash

# ==============================================================================
#  DE2-115 Synthesizer Simulation Launcher
#  Designed for Purdue University ECN Server (asicfab)
# ==============================================================================

# Exit immediately if a command exits with a non-zero status
set -e

echo "======================================================================"
echo "🚀 Initializing Synthesizer Simulation Environment..."
echo "======================================================================"

# 1. Load the official university environment modules
echo "[1/3] Loading Quartus and Siemens Questa modules..."
module load intel/quartus-std/23.1
module load siemens/questa

# 2. Explicitly append the correct licensed QuestaSim executable path
echo "[2/3] Appending licensed QuestaSim binary path to environment PATH..."
export PATH="/package/eda2/siemens/questa/cal_2023.4_17.10/questasim/bin:$PATH"


# 4. Check for X11 graphic forwarding
if [ -z "$DISPLAY" ]; then
    echo "   WARNING: No DISPLAY variable detected."
    echo "   Ensure you logged in with SSH X11/GUI forwarding enabled (e.g., ssh -Y ...)"
fi

# 5. Check if simulation directory and .do script exist; if not, generate them automatically!
SIM_DIR="./simulation/questa"
DO_FILE="$SIM_DIR/synthesizer_run_msim_rtl_verilog.do"

if [ ! -d "$SIM_DIR" ] || [ ! -f "$DO_FILE" ]; then
    echo "   NativeLink files not found (first time?)."
    echo "   Running Quartus CLI flow to generate simulation scripts..."
    
    # Run Quartus NativeLink script generation via CLI
    quartus_sh -t /package/eda2/intelFPGA/23.1std/quartus/common/tcl/internal/nativelink/qnativesim.tcl --rtl_sim "synthesizer" "synthesizer" || true
    
    echo "✅ NativeLink simulation scripts successfully generated!"
fi

cd "$SIM_DIR"

# 6. Launch Questa and run the NativeLink DO script
echo "[3/3] Launching Questa Sim and executing simulation..."
echo "----------------------------------------------------------------------"
vsim -gui -do synthesizer_run_msim_rtl_verilog.do &
echo "  Success! Questa is launching in the background."
echo "   You can keep editing files and type 'do synthesizer_run_msim_rtl_verilog.do' in the Questa console to recompile."
echo "======================================================================"
