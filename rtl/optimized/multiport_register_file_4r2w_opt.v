// ============================================================================
// Module      : multiport_register_file_4r2w_opt
// Description : Optimized 16x8, 4-Read 2-Write (4R2W) Superscalar Register File
//               Architecture: 2-Bank Even/Odd Interleaved + Per-Bank Clock
//               Gating + Hierarchical 8-to-1 -> 2-to-1 Read Selection
//               (Inspired by Tseng & Asanovic, "Banked Multiported Register
//               Files for High-Frequency Superscalar Microprocessors", 2003).
//
//               Key Optimizations over Conventional 4R2W:
//               1. Interleaved 2-Bank Storage (Even Bank: addr[0]==0, Odd Bank:
//                  addr[0]==1), each holding 8 words x 8 bits.
//               2. Per-Bank Write-Enable Gating allows Cadence Genus to insert
//                  Integrated Clock Gating (ICG) per bank, cutting dynamic
//                  register power when a bank is not being written.
//               3. Hierarchical Read Path: 8-to-1 bank muxes followed by a
//                  2-to-1 bank-select mux per read port, reducing capacitive
//                  loading and routing congestion.
// Interface   : 100% pin-compatible with conventional 4R2W register file.
// Standard    : Synthesizable Verilog-2001 (Cadence Genus/Innovus & Vivado 2018)
// ============================================================================

`timescale 1ns / 1ps

module multiport_register_file_4r2w_opt #(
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

    // Interleaved Even (addr[0] == 0) and Odd (addr[0] == 1) banks: 8 x 8 each
    reg [DATA_WIDTH-1:0] even_bank [0:7];
    reg [DATA_WIDTH-1:0] odd_bank  [0:7];

    wire       w1_is_odd  = write_address_1[0];
    wire [2:0] w1_idx     = write_address_1[3:1];
    wire       w2_is_odd  = write_address_2[0];
    wire [2:0] w2_idx     = write_address_2[3:1];

    // Bank-level write enables (enable fine-grained ICG insertion in Genus)
    wire we1_even = write_enable_1 && !w1_is_odd;
    wire we2_even = write_enable_2 && !w2_is_odd;
    wire any_we_even = we1_even || we2_even;

    wire we1_odd  = write_enable_1 &&  w1_is_odd;
    wire we2_odd  = write_enable_2 &&  w2_is_odd;
    wire any_we_odd  = we1_odd  || we2_odd;

    integer i;

    // Even Bank Write Logic (Port 2 priority on collision)
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 8; i = i + 1) even_bank[i] <= {DATA_WIDTH{1'b0}};
        end else if (any_we_even) begin
            if (we1_even) even_bank[w1_idx] <= write_data_1;
            if (we2_even) even_bank[w2_idx] <= write_data_2;
        end
    end

    // Odd Bank Write Logic (Port 2 priority on collision)
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 8; i = i + 1) odd_bank[i] <= {DATA_WIDTH{1'b0}};
        end else if (any_we_odd) begin
            if (we1_odd) odd_bank[w1_idx] <= write_data_1;
            if (we2_odd) odd_bank[w2_idx] <= write_data_2;
        end
    end

    // Hierarchical 2-stage read selection (8-to-1 per bank -> 2-to-1 bank select)
    wire [DATA_WIDTH-1:0] r1_even = even_bank[read_address_1[3:1]];
    wire [DATA_WIDTH-1:0] r1_odd  = odd_bank [read_address_1[3:1]];
    assign read_data_1 = read_address_1[0] ? r1_odd : r1_even;

    wire [DATA_WIDTH-1:0] r2_even = even_bank[read_address_2[3:1]];
    wire [DATA_WIDTH-1:0] r2_odd  = odd_bank [read_address_2[3:1]];
    assign read_data_2 = read_address_2[0] ? r2_odd : r2_even;

    wire [DATA_WIDTH-1:0] r3_even = even_bank[read_address_3[3:1]];
    wire [DATA_WIDTH-1:0] r3_odd  = odd_bank [read_address_3[3:1]];
    assign read_data_3 = read_address_3[0] ? r3_odd : r3_even;

    wire [DATA_WIDTH-1:0] r4_even = even_bank[read_address_4[3:1]];
    wire [DATA_WIDTH-1:0] r4_odd  = odd_bank [read_address_4[3:1]];
    assign read_data_4 = read_address_4[0] ? r4_odd : r4_even;

endmodule
