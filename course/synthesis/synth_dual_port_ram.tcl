# Vivado Synthesis Script for Dual-Port RAM

# Create project
create_project dual_port_ram_synth ./dual_port_ram_synth -part xc7z020clg400-1
set_property target_language Verilog [current_project]

# Add source files
add_files -norecurse {
    ../rtl/clock_gating.v
    ../rtl/sram_cell_array.v
    ../rtl/dual_port_ram_top.v
}

# Add constraints
create_clock -period 10 -name clk [get_ports clk]
set_input_delay -clock clk 2 [get_ports {porta_ale_n porta_rd_n porta_wr_n porta_cs_n portb_ale_n portb_rd_n portb_wr_n portb_cs_n}]
set_output_delay -clock clk 2 [get_ports {arb_grant_a arb_grant_b collision_detect}]

# Set optimization directives
set_property STEPS.SYNTH_DESIGN.ARGS.DIRECTIVE AreaOptimized_high [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.RETIMING true [get_runs synth_1]

# Run synthesis
synth_design -top dual_port_ram_top -flatten_hierarchy rebuilt

# Generate reports
report_timing_summary -file ./reports/timing_summary.rpt
report_utilization -file ./reports/utilization.rpt
report_power -file ./reports/power.rpt
report_clock_utilization -file ./reports/clock_utilization.rpt

# Write checkpoint and netlist
write_checkpoint -force ./checkpoints/post_synth.dcp
write_verilog -force -mode funcsim ./netlist/dual_port_ram_post_synth.v
write_sdf -force ./netlist/dual_port_ram_post_synth.sdf

puts "Synthesis completed successfully!"
