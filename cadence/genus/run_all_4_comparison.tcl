# ============================================================================
# Master Cadence Genus 21.1 Synthesis & Comparison Script (45nm gsclib045)
# Synthesizes all 4 Multi-Port Register File architectures under IDENTICAL
# 45nm library (slow.lib + LEF for real um^2 area) and 100 MHz SDC constraints:
#   1. baseline_2r1w : Conventional 16x8 2R1W (no clock gating)
#   2. opt_2r1w      : 4-Bank Hierarchical + Clock-Gated 16x8 2R1W
#   3. baseline_4r2w : Conventional 16x8 4R2W Superscalar (no clock gating)
#   4. opt_4r2w      : 2-Bank Interleaved + Clock-Gated 16x8 4R2W Superscalar
#
# Run from ~/Digital/multi_port_register_file:
#   genus -f cadence/genus/run_all_4_comparison.tcl
# ============================================================================

file mkdir reports/area
file mkdir reports/power
file mkdir reports/timing
file mkdir reports/synthesis
file mkdir results/baseline
file mkdir results/optimized
file mkdir results/comparison

# Load 45nm library + LEF ONCE (LEF provides true physical cell area in um^2)
set_db init_lib_search_path /home/install/FOUNDRY/digital/45nm/dig/lib
set_db library slow.lib
set_db lef_library [list \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_tech.lef \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_macro.lef \
]

proc synth_variant {tag rtl_file top_mod use_cg out_dir} {
    puts "\n=================================================================="
    puts " SYNTHESIZING: $tag ($top_mod) | Clock Gating: $use_cg"
    puts "=================================================================="

    # Clean previous design only if one is currently loaded
    set existing_designs [get_db designs *]
    if {[llength $existing_designs] > 0} {
        delete_obj $existing_designs
    }

    set_db lp_insert_clock_gating $use_cg

    read_hdl $rtl_file
    elaborate $top_mod
    read_sdc constraints/timing_constraints/baseline_2r1w.sdc

    set_db syn_generic_effort medium
    set_db syn_map_effort medium
    set_db syn_opt_effort medium

    syn_generic
    syn_map
    syn_opt

    report_area   > reports/area/${tag}_area.rpt
    report_power  > reports/power/${tag}_power.rpt
    report_timing > reports/timing/${tag}_timing.rpt
    report_gates  > reports/synthesis/${tag}_gates.rpt
    if {$use_cg eq "true"} {
        report_clock_gating > reports/synthesis/${tag}_clock_gating.rpt
    }

    write_hdl > ${out_dir}/${tag}_netlist.v
    write_sdc > ${out_dir}/${tag}_mapped.sdc
    write_db  -to_file ${out_dir}/${tag}.db
}

# Run all 4 designs under identical 45nm constraints
synth_variant "baseline_2r1w" "rtl/baseline/multiport_register_file.v"           "multiport_register_file"          "false" "results/baseline"
synth_variant "opt_2r1w"      "rtl/optimized/multiport_register_file_2r1w_opt.v" "multiport_register_file_2r1w_opt" "true"  "results/optimized"
synth_variant "baseline_4r2w" "rtl/baseline/multiport_register_file_4r2w.v"      "multiport_register_file_4r2w"     "false" "results/baseline"
synth_variant "opt_4r2w"      "rtl/optimized/multiport_register_file_4r2w_opt.v" "multiport_register_file_4r2w_opt" "true"  "results/optimized"

puts "\n=================================================================="
puts " ALL 4 DESIGNS SYNTHESIZED SUCCESSFULLY ON 45nm gsclib045!"
puts " Reports saved in: reports/{area,power,timing,synthesis}/"
puts "=================================================================="
exit
