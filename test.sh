#!/bin/bash
set -e

PROJECT_ROOT="$(pwd)"
SIM_DIR="$PROJECT_ROOT/simulation/questa"
DO_FILE="synthesizer_run_msim_rtl_verilog.do"
WRAPPER_DO=".interactive_wrapper.do"
CMD_FILE=".sim_cmd.tcl"

module load intel/quartus-std/23.1
module load siemens/questa
export PATH="/package/eda2/siemens/questa/cal_2023.4_17.10/questasim/bin:$PATH"
export MGLS_LICENSE_FILE=28000@LICENSE_SERVER

generate_do() {
    cd "$PROJECT_ROOT"
    grep -q "EDA_NATIVELINK_GENERATE_SCRIPT_ONLY" synthesizer.qsf || \
        echo -e "\nset_global_assignment -name EDA_NATIVELINK_GENERATE_SCRIPT_ONLY ON -section_id eda_simulation" >> synthesizer.qsf
    quartus_sh -t /package/eda2/intelFPGA/23.1std/quartus/common/tcl/internal/nativelink/qnativesim.tcl --rtl_sim "synthesizer" "synthesizer" > /dev/null
    cd "$SIM_DIR"
}

[ -f "$SIM_DIR/$DO_FILE" ] || generate_do
cd "$SIM_DIR"
rm -f "$CMD_FILE" vish_stacktrace.vstf

cat << 'EOF' > "$WRAPPER_DO"
onbreak {resume}

proc safe_quit {} {
    catch {after cancel poll_cmd}
    after idle {quit -f}
}

proc poll_cmd {} {
    if {[file exists .sim_cmd.tcl]} {
        catch {
            set fp [open .sim_cmd.tcl r]
            set cmd [string trim [read $fp]]
            close $fp
            file delete -force .sim_cmd.tcl
            if {$cmd ne ""} { uplevel #0 $cmd }
        }
    }
    after 300 poll_cmd
}

proc recompile_sim {} {
    onbreak {resume}
    do synthesizer_run_msim_rtl_verilog.do
}

toplevel .remote
wm title .remote "Sim Remote"
wm geometry .remote "200x95+80+80"
wm resizable .remote 0 0
wm protocol .remote WM_DELETE_WINDOW {safe_quit}
catch {wm attributes .remote -topmost 1}

button .remote.recomp -text "Recompile & Re-Run" -command {recompile_sim} -pady 6
button .remote.quit   -text "Quit Simulator"     -command {safe_quit}     -pady 4
pack .remote.recomp .remote.quit -fill x -padx 10 -pady 4

poll_cmd
do synthesizer_run_msim_rtl_verilog.do
EOF

setsid vsim -gui -onfinish stop -do "$WRAPPER_DO" >/dev/null 2>&1 &
VSIM_PID=$!

MAIN_PID=$$
(while kill -0 "$VSIM_PID" 2>/dev/null; do sleep 1; done; kill -TERM "$MAIN_PID" 2>/dev/null || true) &
WATCHER_PID=$!

CLEANED=0
cleanup() {
    [ "$CLEANED" -eq 1 ] && return
    CLEANED=1
    kill "$WATCHER_PID" 2>/dev/null || true
    if kill -0 "$VSIM_PID" 2>/dev/null; then
        echo "safe_quit" > "$CMD_FILE" 2>/dev/null || true
        for _ in {1..10}; do kill -0 "$VSIM_PID" 2>/dev/null || break; sleep 0.5; done
    fi
    rm -f "$CMD_FILE" "$WRAPPER_DO" vish_stacktrace.vstf
    exit 0
}
trap cleanup SIGINT SIGTERM EXIT

echo "QuestaSim running. Commands: [r]ecompile, [regen], [q]uit"
while kill -0 "$VSIM_PID" 2>/dev/null; do
    read -r -p "sim> " CMD || break
    case "$CMD" in
        recompile|r) echo "recompile_sim" > "$CMD_FILE" ;;
        regen)       generate_do; echo "recompile_sim" > "$CMD_FILE" ;;
        quit|exit|q) break ;;
        "")          ;;
        *)           echo "$CMD" > "$CMD_FILE" ;;
    esac
done

