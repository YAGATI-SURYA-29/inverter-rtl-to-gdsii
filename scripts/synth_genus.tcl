# ==============================================================================
# Cadence Genus (Common UI) Synthesis Script for inverter
# Usage (from synth/ or project root):
#   genus -f ../scripts/synth_genus.tcl -log genus.log
# Optional override:
#   SKY130_LIB=/path/to/sky130_fd_sc_hd__tt_025C_1v80.lib genus -f ...
# ==============================================================================

set SCRIPT_DIR  [file dirname [file normalize [info script]]]
set ROOT_DIR    [file normalize "$SCRIPT_DIR/.."]
set RTL_DIR     "$ROOT_DIR/rtl"
set CONSTR_DIR  "$ROOT_DIR/constraints"
set PDK_DIR     "$ROOT_DIR/pdk"
set SYNTH_DIR   "$ROOT_DIR/synth"
set NETLIST_DIR "$ROOT_DIR/netlist"
set REPORTS_DIR "$ROOT_DIR/reports"

file mkdir $SYNTH_DIR $NETLIST_DIR $REPORTS_DIR

set TOP_MODULE  "inverter"
set RTL_FILE    "$ROOT_DIR/rtl/inverter.v"
set SDC_FILE    "$ROOT_DIR/constraints/inverter.sdc"

# ------------------------------------------------------------------------------
# 1. Locate SkyWater 130nm Liberty (.lib) file
# ------------------------------------------------------------------------------
set LIB_FILE ""
if {[info exists ::env(SKY130_LIB)] && [file exists $::env(SKY130_LIB)]} {
    set LIB_FILE $::env(SKY130_LIB)
} else {
    # Search inside pdk/ (top-level or nested subdirectories)
    set candidates [concat \
        [glob -nocomplain "$PDK_DIR/*.lib"] \
        [glob -nocomplain "$PDK_DIR/*/*.lib"] \
        [glob -nocomplain "$PDK_DIR/*/*/*.lib"] \
        [glob -nocomplain "$PDK_DIR/*/*/*/*.lib"]]
    foreach f $candidates {
        if {[string match "*tt_025C_1v80*" $f]} {
            set LIB_FILE $f
            break
        }
    }
    if {$LIB_FILE eq "" && [llength $candidates] > 0} {
        set LIB_FILE [lindex $candidates 0]
    }
}

if {$LIB_FILE eq ""} {
    puts "ERROR: No .lib file found in $PDK_DIR and SKY130_LIB is not set."
    puts "Extract/copy your SkyWater 130nm liberty file (e.g. sky130_fd_sc_hd__tt_025C_1v80.lib) into pdk/ or set SKY130_LIB."
    exit 1
}

puts "INFO: Using Liberty library: $LIB_FILE"
puts "INFO: Top module          : $TOP_MODULE"
puts "INFO: RTL file            : $RTL_FILE"
puts "INFO: SDC file            : $SDC_FILE"

# ------------------------------------------------------------------------------
# 2. Setup search paths & read library
# ------------------------------------------------------------------------------
set_db init_lib_search_path [list [file dirname $LIB_FILE] $PDK_DIR]
set_db init_hdl_search_path [list $RTL_DIR]
set_db information_level 7

read_libs $LIB_FILE

# ------------------------------------------------------------------------------
# 3. Read RTL, elaborate, and apply constraints
# ------------------------------------------------------------------------------
read_hdl $RTL_FILE
elaborate $TOP_MODULE
current_design $TOP_MODULE

check_design -unresolved > "$REPORTS_DIR/check_design.rpt"

read_sdc $SDC_FILE

# ------------------------------------------------------------------------------
# 4. Synthesize (generic -> technology map -> optimize)
# ------------------------------------------------------------------------------
set_db syn_generic_effort medium
set_db syn_map_effort     medium
set_db syn_opt_effort     medium

syn_generic
syn_map
syn_opt

# ------------------------------------------------------------------------------
# 5. Write reports
# ------------------------------------------------------------------------------
report_area   > "$REPORTS_DIR/area.rpt"
report_timing > "$REPORTS_DIR/timing.rpt"
report_power  > "$REPORTS_DIR/power.rpt"
report_gates  > "$REPORTS_DIR/gates.rpt"
report_qor    > "$REPORTS_DIR/qor.rpt"

# ------------------------------------------------------------------------------
# 6. Write synthesized netlist, SDC, and Genus DB
# ------------------------------------------------------------------------------
write_hdl > "$NETLIST_DIR/${TOP_MODULE}_netlist.v"
write_sdc > "$NETLIST_DIR/${TOP_MODULE}_synth.sdc"
write_db -to_file "$SYNTH_DIR/${TOP_MODULE}_synth.db"

puts "INFO: Synthesis complete."
puts "INFO: Netlist -> $NETLIST_DIR/${TOP_MODULE}_netlist.v"
puts "INFO: Reports -> $REPORTS_DIR/"
exit
