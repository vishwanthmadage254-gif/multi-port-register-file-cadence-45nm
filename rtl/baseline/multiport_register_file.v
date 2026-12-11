// ============================================================================
// Module      : multiport_register_file
// Description : Conventional 16x8, 2-Read 1-Write (2R1W) Multi-Port Register
//               File (Baseline Architecture).
//               - Rising-edge synchronous write with global write_enable
//               - Synchronous active-low reset (rst_n) for deterministic init
//               - Combinational (asynchronous) independent 2-port read
//               - All 16 registers are writable (R0 is NOT hardwired to 0)
//               - Read-during-write (same address): returns old value before
//                 clock edge and new value immediately after rising clock edge
// Standard    : Synthesizable Verilog-2001 (Cadence Genus/Innovus & Vivado 2018)
// ============================================================================

`timescale 1ns / 1ps

module multiport_register_file #(
    parameter DEPTH      = 16,
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  write_enable,
    input  wire [ADDR_WIDTH-1:0] write_address,
    input  wire [DATA_WIDTH-1:0] write_data,
    input  wire [ADDR_WIDTH-1:0] read_address_1,
    input  wire [ADDR_WIDTH-1:0] read_address_2,
    output wire [DATA_WIDTH-1:0] read_data_1,
    output wire [DATA_WIDTH-1:0] read_data_2
);

    // 16 x 8 storage array
    reg [DATA_WIDTH-1:0] reg_array [0:DEPTH-1];
    integer i;

    // Synchronous write with active-low synchronous reset
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < DEPTH; i = i + 1) begin
                reg_array[i] <= {DATA_WIDTH{1'b0}};
            end
        end else if (write_enable) begin
            reg_array[write_address] <= write_data;
        end
    end

    // Two independent combinational read ports (16-to-1, 8-bit muxes)
    assign read_data_1 = reg_array[read_address_1];
    assign read_data_2 = reg_array[read_address_2];

endmodule
