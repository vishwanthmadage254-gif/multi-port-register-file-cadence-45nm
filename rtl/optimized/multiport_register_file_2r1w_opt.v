// ============================================================================
// Module      : multiport_register_file_2r1w_opt
// Description : Optimized 16x8, 2-Read 1-Write (2R1W) Multi-Port Register File
//               Optimizations over Baseline 2R1W:
//               1. 4-Bank Partitioned Storage (4 banks x 4 words x 8 bits)
//                  with per-bank write-enable signals so Genus inserts
//                  Integrated Clock Gating (ICG) per bank, cutting dynamic
//                  clock/register switching power when idle or writing 1 bank.
//               2. 2-Stage Hierarchical Read Multiplexing (4-to-1 local bank
//                  muxes -> 4-to-1 top-level bank selector) to reduce mux
//                  capacitive loading and switching on unselected banks.
// Interface   : 100% pin-compatible with baseline multiport_register_file.
// Standard    : Synthesizable Verilog-2001 (Cadence Genus/Innovus & Vivado 2018)
// ============================================================================

`timescale 1ns / 1ps

module multiport_register_file_2r1w_opt #(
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

    // 4 banks x 4 registers x 8 bits = 16 x 8 total storage
    reg [DATA_WIDTH-1:0] bank0 [0:3];
    reg [DATA_WIDTH-1:0] bank1 [0:3];
    reg [DATA_WIDTH-1:0] bank2 [0:3];
    reg [DATA_WIDTH-1:0] bank3 [0:3];

    // Upper 2 bits select bank (0..3); lower 2 bits select word inside bank
    wire [1:0] wr_bank = write_address[3:2];
    wire [1:0] wr_idx  = write_address[1:0];

    // Per-bank write enable signals (enables fine-grained clock gating in Genus)
    wire we_bank0 = write_enable && (wr_bank == 2'd0);
    wire we_bank1 = write_enable && (wr_bank == 2'd1);
    wire we_bank2 = write_enable && (wr_bank == 2'd2);
    wire we_bank3 = write_enable && (wr_bank == 2'd3);

    integer i;

    // Bank 0 write
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 4; i = i + 1) bank0[i] <= {DATA_WIDTH{1'b0}};
        end else if (we_bank0) begin
            bank0[wr_idx] <= write_data;
        end
    end

    // Bank 1 write
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 4; i = i + 1) bank1[i] <= {DATA_WIDTH{1'b0}};
        end else if (we_bank1) begin
            bank1[wr_idx] <= write_data;
        end
    end

    // Bank 2 write
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 4; i = i + 1) bank2[i] <= {DATA_WIDTH{1'b0}};
        end else if (we_bank2) begin
            bank2[wr_idx] <= write_data;
        end
    end

    // Bank 3 write
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 4; i = i + 1) bank3[i] <= {DATA_WIDTH{1'b0}};
        end else if (we_bank3) begin
            bank3[wr_idx] <= write_data;
        end
    end

    // Stage 1: Local 4-to-1 bank read muxes for Read Port 1
    wire [1:0] rd1_bank = read_address_1[3:2];
    wire [1:0] rd1_idx  = read_address_1[1:0];
    wire [DATA_WIDTH-1:0] p1_b0 = bank0[rd1_idx];
    wire [DATA_WIDTH-1:0] p1_b1 = bank1[rd1_idx];
    wire [DATA_WIDTH-1:0] p1_b2 = bank2[rd1_idx];
    wire [DATA_WIDTH-1:0] p1_b3 = bank3[rd1_idx];

    // Stage 2: Top-level 4-to-1 bank selector for Read Port 1
    reg [DATA_WIDTH-1:0] rd1_out;
    always @(*) begin
        case (rd1_bank)
            2'd0:    rd1_out = p1_b0;
            2'd1:    rd1_out = p1_b1;
            2'd2:    rd1_out = p1_b2;
            default: rd1_out = p1_b3;
        endcase
    end
    assign read_data_1 = rd1_out;

    // Stage 1: Local 4-to-1 bank read muxes for Read Port 2
    wire [1:0] rd2_bank = read_address_2[3:2];
    wire [1:0] rd2_idx  = read_address_2[1:0];
    wire [DATA_WIDTH-1:0] p2_b0 = bank0[rd2_idx];
    wire [DATA_WIDTH-1:0] p2_b1 = bank1[rd2_idx];
    wire [DATA_WIDTH-1:0] p2_b2 = bank2[rd2_idx];
    wire [DATA_WIDTH-1:0] p2_b3 = bank3[rd2_idx];

    // Stage 2: Top-level 4-to-1 bank selector for Read Port 2
    reg [DATA_WIDTH-1:0] rd2_out;
    always @(*) begin
        case (rd2_bank)
            2'd0:    rd2_out = p2_b0;
            2'd1:    rd2_out = p2_b1;
            2'd2:    rd2_out = p2_b2;
            default: rd2_out = p2_b3;
        endcase
    end
    assign read_data_2 = rd2_out;

endmodule
