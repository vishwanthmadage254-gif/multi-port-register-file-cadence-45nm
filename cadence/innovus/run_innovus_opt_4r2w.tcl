# ============================================================================
# Cadence Innovus 21.1 Automated 45nm Physical Layout Script (Place & Route)
# Design     : opt_4r2w (Optimized 2-Bank Superscalar 16x8 4R2W Register File)
# Technology : Cadence gsclib045 (45nm)
# Run from   : ~/Digital/multi_port_register_file
# Command    : innovus -no_gui -init cadence/innovus/run_innovus_opt_4r2w.tcl
#              (Then type 'win' at innovus> prompt to view the chip layout!)
# ============================================================================

file mkdir reports/drc_lvs
file mkdir results/optimized/innovus_opt_4r2w

# 1. Design import settings
set init_verilog  results/optimized/opt_4r2w_netlist.v
set init_top_cell multiport_register_file_4r2w_opt
set init_lef_file [list \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_tech.lef \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_macro.lef \
]
set init_mmmc_file cadence/innovus/mmmc_opt_4r2w.view
set init_pwr_net   VDD
set init_gnd_net   VSS

init_design

# Set true 45nm process node & auto-generate default vias for M1..M11
setDesignMode -process 45
catch {generateVias}

# 2. Floorplan (Aspect ratio 1.0, 70% utilization, 10 um margin for power rings)
floorPlan -site CoreSite -r 1.0 0.70 10.0 10.0 10.0 10.0

# 3. Connect global power/ground nets
clearGlobalNets
globalNetConnect VDD -type pgpin -pin VDD -inst *
globalNetConnect VSS -type pgpin -pin VSS -inst *
globalNetConnect VDD -type tiehi -inst *
globalNetConnect VSS -type tielo -inst *

# 4. Add VDD/VSS Power Rings (M9 horizontal, M10 vertical)
addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top M9 bottom M9 left M10 right M10} \
    -width {top 1.8 bottom 1.8 left 1.8 right 1.8} \
    -spacing {top 1.0 bottom 1.0 left 1.0 right 1.0} \
    -offset {top 1.8 bottom 1.8 left 1.8 right 1.8}

# 5. Route Standard-Cell Power Rails (Follow Pins on M1..M10)
sroute -connect {corePin} -layerChangeRange {M1 M10} \
    -blockPinTarget {nearestTarget} -corePinTarget {firstAfterRowEnd} \
    -allowJogging 1 -crossoverViaLayerRange {M1 M10} \
    -nets {VDD VSS} -allowLayerChange 1

# 6. Standard-Cell Placement & Optimization
setPlaceMode -fp false
place_opt_design

# 7. Detailed Signal Routing (NanoRoute)
setNanoRouteMode -drouteUseMultiCutViaEffort medium
routeDesign -globalDetail

# 8. Add Filler Cells for complete silicon density
addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER

# 9. Physical Verification (Connectivity + Geometry DRC) & Summary Reports
verifyConnectivity -type all -report reports/drc_lvs/opt_4r2w_connectivity.rpt
verify_drc -report reports/drc_lvs/opt_4r2w_drc.rpt
summaryReport -noHtml -outfile reports/drc_lvs/opt_4r2w_layout_summary.rpt

# 10. Save Routed Design
saveDesign results/optimized/innovus_opt_4r2w/opt_4r2w_routed.enc

puts "=================================================================="
puts " INNOVUS 45nm PHYSICAL LAYOUT COMPLETE: opt_4r2w"
puts " DRC Report  : reports/drc_lvs/opt_4r2w_drc.rpt"
puts " Layout Info : reports/drc_lvs/opt_4r2w_layout_summary.rpt"
puts " Type 'win' below to open the colorful 45nm Chip Layout GUI!"
puts "=================================================================="
