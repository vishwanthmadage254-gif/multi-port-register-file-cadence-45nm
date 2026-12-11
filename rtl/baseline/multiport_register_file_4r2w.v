// ============================================================================
// Module      : multiport_register_file_4r2w
// Description : Conventional 16x8, 4-Read 2-Write (4R2W) Superscalar Register
//               File (2-Issue Superscalar Baseline).
//               - 4 independent combinational read ports
//               - 2 independent rising-edge synchronous write ports
//               - Write collision policy: if both write ports target the same
//                 address in the same cycle, Write Port 2 takes priority.
// Standard    : Synthesizable Verilog-2001 (Cadence Genus/Innovus & Vivado 2018)
// ============================================================================

`timescale 1ns / 1ps

module multiport_register_file_4r2w #(
    parameter DEPTH      = 16,
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
) (
    input  wire                  clk,
    input  wire                  rst_n,

    // Write Port 1
    input  wire                  write_enable_1,
    input  wire [ADDR_WIDTH-1:0] write_address_1,
    input  wire [DATA_WIDTH-1:0] write_data_1,

    // Write Port 2
    input  wire                  write_enable_2,
    input  wire [ADDR_WIDTH-1:0] write_address_2,
    input  wire [DATA_WIDTH-1:0] write_data_2,

    // 4 Independent Read Ports
    input  wire [ADDR_WIDTH-1:0] read_address_1,
    input  wire [ADDR_WIDTH-1:0] read_address_2,
    input  wire [ADDR_WIDTH-1:0] read_address_3,
    input  wire [ADDR_WIDTH-1:0] read_address_4,
    output wire [DATA_WIDTH-1:0] read_data_1,
    output wire [DATA_WIDTH-1:0] read_data_2,
    output wire [DATA_WIDTH-1:0] read_data_3,
    output wire [DATA_WIDTH-1:0] read_data_4
);

    reg [DATA_WIDTH-1:0] reg_array [0:DEPTH-1];
    integer i;

    // Dual-port synchronous write (Port 2 has priority on same-address collision)
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < DEPTH; i = i + 1) begin
                reg_array[i] <= {DATA_WIDTH{1'b0}};
            end
        end else begin
            if (write_enable_1) begin
                reg_array[write_address_1] <= write_data_1;
            end
            if (write_enable_2) begin
                reg_array[write_address_2] <= write_data_2;
            end
        end
    end

    // Four independent combinational 16-to-1 read mux networks
    assign read_data_1 = reg_array[read_address_1];
    assign read_data_2 = reg_array[read_address_2];
    assign read_data_3 = reg_array[read_address_3];
    assign read_data_4 = reg_array[read_address_4];

endmodule
