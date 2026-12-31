#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIM_DIR="$ROOT_DIR/sim"
mkdir -p "$SIM_DIR"
cd "$SIM_DIR"

echo "=== Compiling inverter with Icarus Verilog ==="
iverilog -Wall -o "inverter_sim" "$ROOT_DIR/rtl/inverter.v" "$ROOT_DIR/tb/tb_inverter.v"

echo "=== Running simulation ==="
vvp "inverter_sim" | tee "iverilog_sim.log"

echo "=== Done ==="
echo "Log : $SIM_DIR/iverilog_sim.log"
echo "VCD : $SIM_DIR/inverter.vcd"
echo "View: gtkwave $SIM_DIR/inverter.vcd &"
