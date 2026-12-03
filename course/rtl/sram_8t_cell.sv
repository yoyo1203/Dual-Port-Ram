// Optional transistor-style SRAM cell (not instantiated by sram_cell_array.sv).
// For custom analog/SPICE-style flows only; dual-port sim uses behavioral array.

module sram_8t_cell (
    input  logic clk,
    input  logic rst_n,

    input  logic wl_a,
    input  logic we_a,
    inout  wire  bl_a,
    inout  wire  blb_a,

    input  logic wl_b,
    input  logic we_b,
    inout  wire  bl_b,
    inout  wire  blb_b,

    output logic q,
    output logic qb
);

    logic storage_q, storage_qb;

    wire pass_a_n = wl_a && we_a;
    wire pass_a_p = wl_a && !we_a;
    wire pass_b_n = wl_b && we_b;
    wire pass_b_p = wl_b && !we_b;

    // One procedural block only: VCS forbids always_latch + always_ff on same variable.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            storage_q  <= 1'b0;
            storage_qb <= 1'b1;
        end else if (pass_a_n) begin
            storage_q  <= bl_a;
            storage_qb <= blb_a;
        end else if (pass_b_n) begin
            storage_q  <= bl_b;
            storage_qb <= blb_b;
        end
    end

    assign bl_a  = pass_a_p ? storage_q  : 1'bz;
    assign blb_a = pass_a_p ? storage_qb : 1'bz;
    assign bl_b  = pass_b_p ? storage_q  : 1'bz;
    assign blb_b = pass_b_p ? storage_qb : 1'bz;

    assign q  = storage_q;
    assign qb = storage_qb;

endmodule

