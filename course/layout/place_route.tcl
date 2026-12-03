# Placement and Routing Script

# Load synthesized design
open_checkpoint ../synthesis/checkpoints/post_synth.dcp

# Implementation settings
set_property STEPS.OPT_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.PLACE_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.PHYS_OPT_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]

# Run implementation
opt_design
place_design
phys_opt_design
route_design

# Generate reports
report_timing_summary -file ./reports/post_route_timing.rpt
report_utilization -file ./reports/post_route_utilization.rpt
report_power -file ./reports/post_route_power.rpt
report_drc -file ./reports/drc.rpt

# Write outputs
write_checkpoint -force ./checkpoints/post_route.dcp
write_bitstream -force ./output/dual_port_ram.bit
write_verilog -force -mode timesim ./netlist/dual_port_ram_post_route.v
write_sdf -force ./netlist/dual_port_ram_post_route.sdf

puts "Place and Route completed successfully!"
