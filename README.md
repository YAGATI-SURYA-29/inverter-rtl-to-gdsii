# CMOS Inverter RTL-to-GDSII (SKY130A)

Standalone CMOS inverter ASIC flow from Verilog RTL to GDSII on
SkyWater 130nm HD (`sky130_fd_sc_hd`) using LibreLane.

![Inverter Layout](signoff/render/inverter.png)
### Full-Die KLayout View
![Inverter KLayout View](signoff/render/inverter_klayout.png)
## Signoff Summary (`RUN_2026-12-27_11-13-48`)

| Metric / Check | Value |
| :--- | :--- |
| PDK / Library | SKY130A (`sky130_fd_sc_hd`) |
| Die / core area | 3600.00 / 1856.78 um^2 (60 x 60 um die) |
| Non-filler stdcell | 46.2944 um^2 (2.49% util, 27 cells) |
| Cells | `inv_4`, 2x buffers, taps, fillers/decaps |
| Delay (excl. 2 ns in) | `ff`: 253.8 / `tt`: 373.6 / `ss`: 682.0 ps |
| Slack (`ff`/`tt`/`ss`) | 5.496 / 5.376 / 5.068 ns (all MET) |
| Power (`tt` / worst) | 1.181 uW / 1.372 uW |
| DRC (Magic/KLay./Rte) | 0 / 0 / 0 errors |
| LVS (Netgen) | 0 errors, 0 diffs, 0 unmatched |
| Ant./Slew/Cap/PDN | 0 violations (all 9 corners) |

## Repository Structure

- `rtl/inverter.v` - Inverter Verilog RTL
- `tb/tb_inverter.v` - Testbench
- `constraints/inverter.sdc` - Timing constraints
- `scripts/` - Icarus, Yosys, LibreLane, Genus, Xcelium scripts
- `config.json` - Root LibreLane config for this run
- `pdk/` - PDK notes
- `reports/` - Signoff summary reference
- `signoff/` - GDSII, LEF/DEF/ODB, netlists, SPICE, LIB/SDF/SPEF/SDC,
  layout PNG, metrics, and Netgen LVS reports

## How to Run

    bash scripts/run_iverilog.sh
    bash scripts/run_yosys.sh
    python3 -m librelane --dockerized config.json
