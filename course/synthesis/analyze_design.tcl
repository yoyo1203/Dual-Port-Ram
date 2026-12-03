# Design Analysis Script

# Open synthesized design
open_checkpoint ./checkpoints/post_synth.dcp

# Analyze timing
report_timing -max_paths 100 -file ./reports/detailed_timing.rpt

# Analyze resource usage
report_utilization -hierarchical -file ./reports/hierarchical_utilization.rpt

# Analyze power
read_saif "./simulation/power.saif"
report_power -file ./reports/detailed_power.rpt

# Analyze clock network
report_clock_networks -file ./reports/clock_network.rpt

# Analyze congestion
report_congestion -file ./reports/congestion.rpt

puts "Design analysis completed!"
