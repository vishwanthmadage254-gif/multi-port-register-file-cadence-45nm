# ============================================================================
# Timing Constraints (SDC) - Baseline 16x8 2R1W Multi-Port Register File
# Technology : Cadence gsclib045 (45nm)
# Target Clk : 100 MHz (Period = 10.0 ns)
# ============================================================================

# Primary clock definition (10 ns = 100 MHz)
create_clock -name clk -period 10.0 -waveform {0 5.0} [get_ports clk]

# Clock uncertainty (jitter + skew margin)
set_clock_uncertainty 0.2 [get_clocks clk]

# Input delays on all non-clock input ports
set_input_delay -max 1.0 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]

# Output delays on all output ports
set_output_delay -max 1.0 -clock clk [all_outputs]

# Output capacitive load (0.05 pF = 50 fF)
set_load 0.05 [all_outputs]
