interface dual_port_ram_if(input logic clk, input logic rst_n);
    // Port A
    wire [7:0] porta_ad;
    logic porta_ale_n;
    logic porta_rd_n;
    logic porta_wr_n;
    logic porta_cs_n;

    // Port B
    wire [7:0] portb_ad;
    logic portb_ale_n;
    logic portb_rd_n;
    logic portb_wr_n;
    logic portb_cs_n;

    // Arbitration
    logic arb_grant_a;
    logic arb_grant_b;
    logic collision_detect;

    // Power Management
    logic sleep_mode;
    logic retention_mode;

    // Clocking blocks
    clocking driver_cb @(posedge clk);
        default input #1ns output #1ns;
        output porta_ale_n, porta_rd_n, porta_wr_n, porta_cs_n;
        output portb_ale_n, portb_rd_n, portb_wr_n, portb_cs_n;
        output sleep_mode, retention_mode;
        inout porta_ad;
        inout portb_ad;
        input arb_grant_a, arb_grant_b, collision_detect;
    endclocking

    clocking monitor_cb @(posedge clk);
        default input #1ns output #1ns;
        input porta_ale_n, porta_rd_n, porta_wr_n, porta_cs_n;
        input portb_ale_n, portb_rd_n, portb_wr_n, portb_cs_n;
        input arb_grant_a, arb_grant_b, collision_detect;
        input sleep_mode, retention_mode;
        inout porta_ad;
        inout portb_ad;
    endclocking

    // Modports
    modport DUT (
        input clk, rst_n,
        inout porta_ad,
        input porta_ale_n, porta_rd_n, porta_wr_n, porta_cs_n,
        inout portb_ad,
        input portb_ale_n, portb_rd_n, portb_wr_n, portb_cs_n,
        output arb_grant_a, arb_grant_b, collision_detect,
        input sleep_mode, retention_mode
    );

    modport DRIVER (clocking driver_cb);
    modport MONITOR (clocking monitor_cb);
    modport TEST (output sleep_mode, retention_mode);

endinterface

