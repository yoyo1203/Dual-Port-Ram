# Static Timing Analysis Script

# Load post-route design
open_checkpoint ./checkpoints/post_route.dcp

# Setup timing analysis
create_clock -period 10 -name clk [get_ports clk]
set_input_delay -clock clk 2 [all_inputs]
set_output_delay -clock clk 2 [all_outputs]
set_clock_uncertainty 0.5 [get_clocks clk]

# Report timing
report_timing -max_paths 100 -delay_type min_max -file ./reports/setup_hold_timing.rpt

# Check timing constraints
check_timing -verbose -file ./reports/timing_check.rpt

# Analyze clock skew
report_clock_skew -file ./reports/clock_skew.rpt

# Generate timing summary
report_timing_summary -file ./reports/final_timing_summary.rpt

puts "STA completed successfully!"
