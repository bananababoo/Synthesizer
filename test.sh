#!/bin/bash
set -e

PROJECT="synthesizer"
QSF_FILE="${PROJECT}.qsf"
SIM_DIR="simulation/questa"
BASE_DO="${PROJECT}_run_msim_rtl_verilog.do"

module load intel/quartus-std/23.1
module load siemens/questa
export PATH="/package/eda2/siemens/questa/cal_2023.4_17.10/questasim/bin:$PATH"
export MGLS_LICENSE_FILE=28000@LICENSE_SERVER

# Clean up any invalid assignment names from earlier runs
sed -i '/EDA_NATIVELINK_RUN_SIM_BENCH/d' "$QSF_FILE"

# 1. Read all testbench names defined in synthesizer.qsf
TBS=($(grep "EDA_TEST_BENCH_NAME" "$QSF_FILE" | awk '{print $4}'))

if [ ${#TBS[@]} -eq 0 ]; then
    echo "Error: No testbenches found in $QSF_FILE."
    exit 1
fi

grep -q "EDA_NATIVELINK_GENERATE_SCRIPT_ONLY" "$QSF_FILE" || \
    printf "\nset_global_assignment -name EDA_NATIVELINK_GENERATE_SCRIPT_ONLY ON -section_id eda_simulation\n" >> "$QSF_FILE"

mkdir -p "$SIM_DIR"

# 2. Generate a dedicated .do script for EVERY testbench in synthesizer.qsf
for tb in "${TBS[@]}"; do
    echo "Generating NativeLink script for: $tb"
    sed -i '/EDA_NATIVELINK_SIMULATION_TEST_BENCH/d' "$QSF_FILE"
    printf "\nset_global_assignment -name EDA_NATIVELINK_SIMULATION_TEST_BENCH %s -section_id eda_simulation\n" "$tb" >> "$QSF_FILE"
    
    quartus_sh -t /package/eda2/intelFPGA/23.1std/quartus/common/tcl/internal/nativelink/qnativesim.tcl \
        --rtl_sim "$PROJECT" "$PROJECT" > nsim_gen.log 2>&1
    
    # Patch include paths and save as run_<tb>.do
    sed -i 's|vlog -sv|vlog -sv +incdir+../../src +incdir+../..|g' "$SIM_DIR/$BASE_DO"
    cp "$SIM_DIR/$BASE_DO" "$SIM_DIR/run_${tb}.do"
done

# 3. Symlink any .hex memory initialization files into simulation/questa/
find . -maxdepth 3 -name "*.hex" | while read -r hexfile; do
    ln -sf "../../${hexfile#./}" "$SIM_DIR/$(basename "$hexfile")"
done

cd "$SIM_DIR"

TCL_TB_LIST="${TBS[*]}"
DEFAULT_TB="${TBS[0]}"

# 4. Create Sim Remote GUI with Dropdown Selector + Recompile + Quit
cat << EOF > .wrapper.do
onbreak {resume}

set tb_list [list $TCL_TB_LIST]
set current_tb "$DEFAULT_TB"

proc run_selected {} {
    global current_tb
    onbreak {resume}
    catch {quit -sim}
    puts "=== Running testbench: \$current_tb ==="
    do "run_\${current_tb}.do"
}

proc on_tb_select {selected} {
    global current_tb
    set current_tb \$selected
    run_selected
}

toplevel .remote
wm title .remote "Sim Remote"
wm protocol .remote WM_DELETE_WINDOW {quit -f}
catch {wm attributes .remote -topmost 1}

label .remote.lbl -text "Select Testbench:"
tk_optionMenu .remote.menu current_tb {*}$TCL_TB_LIST
.remote.menu configure -width 18

set m [.remote.menu cget -menu]
for {set i 0} {\$i <= [\$m index end]} {incr i} {
    set val [\$m entrycget \$i -label]
    \$m entryconfigure \$i -command [list on_tb_select \$val]
}

button .remote.r -text "Recompile & Run" -command run_selected -width 20 -pady 5
button .remote.q -text "Quit"            -command {quit -f}     -width 20 -pady 5

pack .remote.lbl -padx 10 -pady {8 0}
pack .remote.menu -padx 10 -pady 4
pack .remote.r .remote.q -padx 10 -pady 5

run_selected
EOF

# 5. Launch Questa GUI
vsim -gui -onfinish stop -do .wrapper.do > vsim_launch.log 2>&1 &
echo "Questa launched with ${#TBS[@]} testbenches loaded. Logs: $SIM_DIR/vsim_launch.log"