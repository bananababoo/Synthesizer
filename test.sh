#!/bin/bash
set -e

SIM_DIR="simulation/questa"
DO_FILE="synthesizer_run_msim_rtl_verilog.do"

module load intel/quartus-std/23.1
module load siemens/questa
export PATH="/package/eda2/siemens/questa/cal_2023.4_17.10/questasim/bin:$PATH"
export MGLS_LICENSE_FILE=28000@LICENSE_SERVER

if [ ! -f "$SIM_DIR/$DO_FILE" ]; then
    grep -q "EDA_NATIVELINK_GENERATE_SCRIPT_ONLY" synthesizer.qsf || \
        echo -e "\nset_global_assignment -name EDA_NATIVELINK_GENERATE_SCRIPT_ONLY ON -section_id eda_simulation" >> synthesizer.qsf
    quartus_sh -t /package/eda2/intelFPGA/23.1std/quartus/common/tcl/internal/nativelink/qnativesim.tcl --rtl_sim "synthesizer" "synthesizer" > /dev/null
fi

cd "$SIM_DIR"

cat << 'EOF' > .wrapper.do
onbreak {resume}

proc recompile {} {
    onbreak {resume}
    do synthesizer_run_msim_rtl_verilog.do
}

toplevel .remote
wm title .remote "Sim Remote"
wm protocol .remote WM_DELETE_WINDOW {quit -f}
catch {wm attributes .remote -topmost 1}

button .remote.r -text "Recompile" -command recompile -width 18 -pady 5
button .remote.q -text "Quit"      -command {quit -f} -width 18 -pady 5
pack .remote.r .remote.q -padx 10 -pady 5

recompile
EOF

vsim -gui -onfinish stop -do .wrapper.do >/dev/null 2>&1 &

