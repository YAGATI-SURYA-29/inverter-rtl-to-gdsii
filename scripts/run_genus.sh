#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SYNTH_DIR="$ROOT_DIR/synth"
mkdir -p "$SYNTH_DIR" "$ROOT_DIR/netlist" "$ROOT_DIR/reports"
cd "$SYNTH_DIR"

if ! command -v genus >/dev/null 2>&1; then
    echo "ERROR: 'genus' (Cadence Genus) not found in PATH."
    echo "Load your Cadence environment first, or use scripts/run_yosys.sh for open-source synthesis."
    exit 1
fi

echo "=== Running Cadence Genus synthesis for inverter ==="
genus -no_gui -files "$ROOT_DIR/scripts/synth_genus.tcl" -log "$SYNTH_DIR/genus.log"

echo "=== Done ==="
echo "Netlist: $ROOT_DIR/netlist/inverter_netlist.v"
echo "Reports: $ROOT_DIR/reports/"
