package dual_port_ram_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "dual_port_ram_transaction.sv"
    `include "dual_port_ram_config.sv"
    `include "dual_port_ram_sequencer.sv"
    `include "dual_port_ram_driver.sv"
    `include "dual_port_ram_monitor.sv"
    `include "dual_port_ram_agent.sv"
    `include "dual_port_ram_scoreboard.sv"
    `include "dual_port_ram_coverage.sv"
    `include "dual_port_ram_env.sv"
    `include "dual_port_ram_sequences.sv"
    `include "dual_port_ram_test.sv"
endpackage

