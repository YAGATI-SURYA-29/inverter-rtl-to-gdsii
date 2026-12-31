#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PDK_DIR="$ROOT_DIR/pdk"
SYNTH_DIR="$ROOT_DIR/synth"
NETLIST_DIR="$ROOT_DIR/netlist"
REPORTS_DIR="$ROOT_DIR/reports"
mkdir -p "$SYNTH_DIR" "$NETLIST_DIR" "$REPORTS_DIR"

if ! command -v yosys >/dev/null 2>&1; then
    echo "ERROR: 'yosys' not found in PATH."
    echo "Activate your LibreLane environment (or install yosys) first."
    exit 1
fi

# Auto-detect SKY130 .lib inside pdk/ (or use SKY130_LIB env var)
LIB_FILE="${SKY130_LIB:-}"
if [[ -z "$LIB_FILE" ]]; then
    LIB_FILE="$(find "$PDK_DIR" -type f -name "*tt_025C_1v80*.lib" 2>/dev/null | head -n 1 || true)"
fi
if [[ -z "$LIB_FILE" ]]; then
    LIB_FILE="$(find "$PDK_DIR" -type f -name "*.lib" 2>/dev/null | head -n 1 || true)"
fi

YS_SCRIPT="$SYNTH_DIR/yosys_run.ys"
if [[ -n "$LIB_FILE" && -f "$LIB_FILE" ]]; then
    echo "INFO: Mapping to Liberty library: $LIB_FILE"
    cat > "$YS_SCRIPT" <<EOF
read_verilog $ROOT_DIR/rtl/inverter.v
hierarchy -check -top inverter
synth -top inverter
dfflibmap -liberty $LIB_FILE
abc -liberty $LIB_FILE
opt_clean -purge
tee -o $REPORTS_DIR/yosys_gates_area.rpt stat -liberty $LIB_FILE
write_verilog -noattr $NETLIST_DIR/inverter_yosys_netlist.v
EOF
else
    echo "INFO: No .lib found in pdk/ (and SKY130_LIB unset). Running generic Yosys synthesis."
    cat > "$YS_SCRIPT" <<EOF
read_verilog $ROOT_DIR/rtl/inverter.v
hierarchy -check -top inverter
synth -top inverter
opt_clean -purge
tee -o $REPORTS_DIR/yosys_gates_generic.rpt stat
write_verilog -noattr $NETLIST_DIR/inverter_generic_netlist.v
EOF
fi

echo "=== Running Yosys synthesis for inverter ==="
yosys -s "$YS_SCRIPT" | tee "$SYNTH_DIR/yosys.log"

echo "=== Done ==="
echo "Netlist: $NETLIST_DIR/"
echo "Reports: $REPORTS_DIR/"
