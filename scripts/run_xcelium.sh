#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIM_DIR="$ROOT_DIR/sim"
mkdir -p "$SIM_DIR"
cd "$SIM_DIR"

if ! command -v xrun >/dev/null 2>&1; then
    echo "ERROR: 'xrun' (Cadence Xcelium) not found in PATH."
    echo "Load your Cadence environment first, or use scripts/run_iverilog.sh on Ubuntu."
    exit 1
fi

echo "=== Running Cadence Xcelium simulation for inverter ==="
xrun -access +rwc -timescale 1ns/1ps \
    -l "$SIM_DIR/xcelium_sim.log" \
    "$ROOT_DIR/rtl/inverter.v" \
    "$ROOT_DIR/tb/tb_inverter.v"

echo "=== Done ==="
echo "Log: $SIM_DIR/xcelium_sim.log"
