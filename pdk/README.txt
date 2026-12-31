Place or extract your SkyWater 130nm PDK Liberty (.lib) files here.
Example:
  sky130_fd_sc_hd__tt_025C_1v80.lib

Both scripts/synth_genus.tcl and scripts/run_yosys.sh automatically search this directory
for a *tt_025C_1v80*.lib file (or fall back to the first *.lib found). You can also override
the path via:
  export SKY130_LIB=/full/path/to/sky130_fd_sc_hd__tt_025C_1v80.lib
