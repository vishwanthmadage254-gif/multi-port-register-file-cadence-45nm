# ============================================================================
# Cadence Genus 21.1 Synthesis Script (Common UI)
# Design     : Baseline 16x8 2R1W Multi-Port Register File
# Technology : Cadence gsclib045 (45nm) - slow.lib corner
# Run from   : ~/Digital/multi_port_register_file
# Command    : genus -f cadence/genus/synth_baseline.tcl
# ============================================================================

# Create output directories if they do not exist
file mkdir reports/area
file mkdir reports/power
file mkdir reports/timing
file mkdir reports/synthesis
file mkdir results/baseline

# 1. Setup 45nm standard-cell library & LEF paths (confirmed on college server)
#    Loading LEF ensures real physical cell area (um^2) is reported in Genus.
set_db init_lib_search_path /home/install/FOUNDRY/digital/45nm/dig/lib
set_db library slow.lib
set_db lef_library [list \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_tech.lef \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_macro.lef \
]

# 2. Read RTL and elaborate top module
read_hdl rtl/baseline/multiport_register_file.v
elaborate multiport_register_file

# 3. Apply timing constraints (100 MHz clock, same for all compared designs)
read_sdc constraints/timing_constraints/baseline_2r1w.sdc

# 4. Run synthesis stages
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium

syn_generic
syn_map
syn_opt

# 5. Generate reports
report_area   > reports/area/baseline_2r1w_area.rpt
report_power  > reports/power/baseline_2r1w_power.rpt
report_timing > reports/timing/baseline_2r1w_timing.rpt
report_gates  > reports/synthesis/baseline_2r1w_gates.rpt

# 6. Export synthesized netlist, SDC, and Genus database (for GUI & Innovus)
write_hdl > results/baseline/multiport_register_file_netlist.v
write_sdc > results/baseline/multiport_register_file_mapped.sdc
write_db  -to_file results/baseline/baseline_2r1w.db

puts "=================================================================="
puts " GENUS SYNTHESIS COMPLETE: Baseline 16x8 2R1W (gsclib045 slow.lib)"
puts " Reports saved in: reports/{area,power,timing,synthesis}/"
puts " Netlist saved in: results/baseline/multiport_register_file_netlist.v"
puts " To view gate schematic: genus -f cadence/genus/view_baseline_schematic.tcl"
puts "=================================================================="

exit
