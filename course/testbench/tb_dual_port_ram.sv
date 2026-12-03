`timescale 1ns/1ps

module tb_dual_port_ram;
    import uvm_pkg::*;
    import dual_port_ram_pkg::*;

    // Clock and reset
    logic clk = 0;
    logic rst_n = 0;

    // Clock generation
    always #5 clk = ~clk; // 100MHz clock

    // Interface: connect TB nets to ports - drive rst_n below, never assign dut_if.rst_n
    // (VCS VIPCBD: variable input ports of an interface cannot be driven hierarchically).
    dual_port_ram_if dut_if(.clk(clk), .rst_n(rst_n));

    // DUT instantiation
    dual_port_ram_top #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(8),
        .MEM_DEPTH(256)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        // Port A
        .porta_ad(dut_if.porta_ad),
        .porta_ale_n(dut_if.porta_ale_n),
        .porta_rd_n(dut_if.porta_rd_n),
        .porta_wr_n(dut_if.porta_wr_n),
        .porta_cs_n(dut_if.porta_cs_n),

        // Port B
        .portb_ad(dut_if.portb_ad),
        .portb_ale_n(dut_if.portb_ale_n),
        .portb_rd_n(dut_if.portb_rd_n),
        .portb_wr_n(dut_if.portb_wr_n),
        .portb_cs_n(dut_if.portb_cs_n),

        // Arbitration
        .arb_grant_a(dut_if.arb_grant_a),
        .arb_grant_b(dut_if.arb_grant_b),
        .collision_detect(dut_if.collision_detect),

        // Power Management
        .sleep_mode(dut_if.sleep_mode),
        .retention_mode(dut_if.retention_mode)
    );

    // Initial block
    initial begin
        // Set interface to test mode
        dut_if.sleep_mode = 0;
        dut_if.retention_mode = 0;

        // Set virtual interface in config DB for test and all descendants
        uvm_config_db#(virtual dual_port_ram_if)::set(null, "uvm_test_top*", "vif", dut_if);

        // Reset sequence runs in parallel with UVM phases
        fork
            begin
                rst_n = 0; // drive TB reset net (same net connected to dut_if.rst_n and DUT)
                repeat(10) @(posedge clk);
                rst_n = 1;
            end
        join_none

        // Select the test via +UVM_TESTNAME=<test_name>
        run_test();
    end

    // GTKWave-friendly VCD with +WAVE [+WAVE_STEM=name]. Omit +WAVE for no VCD (smaller/faster runs).
    // FSDB only when VERDI_FSDB is defined at compile-time (Verdi flow).
    initial begin
        if ($test$plusargs("WAVE")) begin
            string stem = "dual_port_ram";
            void'($value$plusargs("WAVE_STEM=%s", stem));
            $dumpfile({stem, ".vcd"});
            $dumpvars(0, $root.tb_dual_port_ram);
`ifdef VERDI_FSDB
            $fsdbDumpfile({stem, ".fsdb"});
            $fsdbDumpvars(0, $root.tb_dual_port_ram);
`endif
        end
    end

    // Simulation timeout
    initial begin
        #5000000; // 5ms timeout
        $display("Simulation timeout!");
        $finish;
    end

endmodule

