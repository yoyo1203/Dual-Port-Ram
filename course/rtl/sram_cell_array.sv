// Dual-port SRAM behavioral model (same ports as original top-level array).
// The previous per-bit sram_8t_cell mesh was not legal for VCS (inout must be
// nets; qb cannot be ~memory[i][j]; cells and always_ff both drove memory).
// Transistor-level cell is in sram_8t_cell.sv for separate flows if needed.

module sram_cell_array #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8,
    parameter MEM_DEPTH  = 256
)(
    input  logic                       clk,
    input  logic                       rst_n,

    input  logic [ADDR_WIDTH-1:0]      addr_a,
    input  logic                       we_a,
    input  logic                       re_a,
    input  logic [DATA_WIDTH-1:0]      data_a_in,
    output logic [DATA_WIDTH-1:0]      data_a_out,

    input  logic [ADDR_WIDTH-1:0]      addr_b,
    input  logic                       we_b,
    input  logic                       re_b,
    input  logic [DATA_WIDTH-1:0]      data_b_in,
    output logic [DATA_WIDTH-1:0]      data_b_out,

    output logic                       collision_detect
);

    logic [DATA_WIDTH-1:0] memory [0:MEM_DEPTH-1];

    always_comb begin
        collision_detect = 1'b0;
        if ((we_a || re_a) && (we_b || re_b) && (addr_a == addr_b)) begin
            if (we_a && we_b)
                collision_detect = 1'b1;
            else if ((we_a && re_b) || (re_a && we_b))
                collision_detect = 1'b1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_a_out <= '0;
            data_b_out <= '0;
            for (int k = 0; k < MEM_DEPTH; k++)
                memory[k] <= '0;
        end else begin
            if (re_a && !collision_detect)
                data_a_out <= memory[addr_a];
            if (re_b && !collision_detect)
                data_b_out <= memory[addr_b];
            if (we_a && !collision_detect)
                memory[addr_a] <= data_a_in;
            if (we_b && !collision_detect)
                memory[addr_b] <= data_b_in;
        end
    end

endmodule

