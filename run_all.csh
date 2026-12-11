#!/bin/csh
# ============================================================================
# One-Click Verification & 45nm Synthesis Runner for MobaXterm (C-Shell)
# Run from ~/Digital/multi_port_register_file:
#   csh run_all.csh
# ============================================================================

echo "================================================================"
echo " STEP 1: Xcelium Simulation - 2R1W Baseline vs Optimized"
echo "================================================================"
xrun -access +rwc \
    rtl/baseline/multiport_register_file.v \
    rtl/optimized/multiport_register_file_2r1w_opt.v \
    testbench/optimized_tb/tb_2r1w_opt.v

echo "================================================================"
echo " STEP 2: Xcelium Simulation - 4R2W Superscalar Baseline vs Opt"
echo "================================================================"
xrun -access +rwc \
    rtl/baseline/multiport_register_file_4r2w.v \
    rtl/optimized/multiport_register_file_4r2w_opt.v \
    testbench/baseline_tb/tb_4r2w_compare.v

echo "================================================================"
echo " STEP 3: Cadence Genus 45nm Synthesis (All 4 Architectures)"
echo "================================================================"
genus -f cadence/genus/run_all_4_comparison.tcl

echo "================================================================"
echo " STEP 4: SUMMARY OF 45nm AREA, POWER, AND TIMING REPORTS"
echo "================================================================"
foreach tag (baseline_2r1w opt_2r1w baseline_4r2w opt_4r2w)
    echo ""
    echo ">>> [$tag] AREA <<<"
    tail -n 6 reports/area/${tag}_area.rpt
    echo ">>> [$tag] POWER <<<"
    grep -E "Category|register|logic|clock|Subtotal" reports/power/${tag}_power.rpt
    echo ">>> [$tag] TIMING (Critical Path) <<<"
    grep -E "Path 1:|Startpoint:|Endpoint:|Data Path:|Slack:" reports/timing/${tag}_timing.rpt
end
