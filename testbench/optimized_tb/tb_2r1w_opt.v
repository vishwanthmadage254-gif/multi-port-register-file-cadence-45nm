// ============================================================================
// Testbench   : tb_2r1w_opt
// Description : Self-checking equivalence testbench verifying Optimized 2R1W
//               against BOTH the golden reference model AND Baseline 2R1W.
// ============================================================================

`timescale 1ns / 1ps

module tb_2r1w_opt;

    localparam DEPTH      = 16;
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 4;
    localparam CLK_PERIOD = 10;

    reg                   clk;
    reg                   rst_n;
    reg                   write_enable;
    reg  [ADDR_WIDTH-1:0] write_address;
    reg  [DATA_WIDTH-1:0] write_data;
    reg  [ADDR_WIDTH-1:0] read_address_1;
    reg  [ADDR_WIDTH-1:0] read_address_2;

    wire [DATA_WIDTH-1:0] base_rd1, base_rd2;
    wire [DATA_WIDTH-1:0] opt_rd1,  opt_rd2;

    reg [DATA_WIDTH-1:0] ref_mem [0:DEPTH-1];
    integer i, err_count, test_count, seed;

    multiport_register_file #(
        .DEPTH(DEPTH), .DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) dut_base (
        .clk(clk), .rst_n(rst_n),
        .write_enable(write_enable), .write_address(write_address), .write_data(write_data),
        .read_address_1(read_address_1), .read_address_2(read_address_2),
        .read_data_1(base_rd1), .read_data_2(base_rd2)
    );

    multiport_register_file_2r1w_opt #(
        .DEPTH(DEPTH), .DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) dut_opt (
        .clk(clk), .rst_n(rst_n),
        .write_enable(write_enable), .write_address(write_address), .write_data(write_data),
        .read_address_1(read_address_1), .read_address_2(read_address_2),
        .read_data_1(opt_rd1), .read_data_2(opt_rd2)
    );

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    initial begin
        $dumpfile("opt_2r1w.vcd");
        $dumpvars(0, tb_2r1w_opt);
    end

    task check_all;
        input [255:0] label;
        begin
            #1;
            test_count = test_count + 1;
            if (opt_rd1 !== ref_mem[read_address_1] || opt_rd1 !== base_rd1) begin
                $display("[FAIL] %0s Port1 addr=%0d ref=0x%02h base=0x%02h opt=0x%02h @ %0t",
                         label, read_address_1, ref_mem[read_address_1], base_rd1, opt_rd1, $time);
                err_count = err_count + 1;
            end
            if (opt_rd2 !== ref_mem[read_address_2] || opt_rd2 !== base_rd2) begin
                $display("[FAIL] %0s Port2 addr=%0d ref=0x%02h base=0x%02h opt=0x%02h @ %0t",
                         label, read_address_2, ref_mem[read_address_2], base_rd2, opt_rd2, $time);
                err_count = err_count + 1;
            end
        end
    endtask

    task apply_cycle;
        input                  we;
        input [ADDR_WIDTH-1:0] waddr;
        input [DATA_WIDTH-1:0] wdata;
        input [ADDR_WIDTH-1:0] raddr1;
        input [ADDR_WIDTH-1:0] raddr2;
        input [255:0]          label;
        begin
            @(negedge clk);
            write_enable   = we;
            write_address  = waddr;
            write_data     = wdata;
            read_address_1 = raddr1;
            read_address_2 = raddr2;
            check_all(label);
            @(posedge clk);
            if (we) ref_mem[waddr] = wdata;
            check_all(label);
        end
    endtask

    initial begin
        err_count = 0; test_count = 0; seed = 32'h2026_2001;
        rst_n = 1'b0; write_enable = 1'b0; write_address = 4'd0; write_data = 8'h00;
        read_address_1 = 4'd0; read_address_2 = 4'd0;
        for (i = 0; i < DEPTH; i = i + 1) ref_mem[i] = 8'h00;

        repeat (2) @(posedge clk);
        @(negedge clk); rst_n = 1'b1;

        for (i = 0; i < DEPTH; i = i + 1)
            apply_cycle(1'b1, i[3:0], (8'hC0 + i[7:0]), i[3:0], (15 - i), "Directed_Fill");

        for (i = 0; i < 250; i = i + 1)
            apply_cycle($random(seed) & 1'b1, $random(seed) & 4'hF, $random(seed) & 8'hFF,
                        $random(seed) & 4'hF, $random(seed) & 4'hF, "Random_2R1W");

        $display("============================================================");
        $display(" 2R1W Baseline vs Optimized Equivalence | Checks: %0d | Errors: %0d", test_count, err_count);
        if (err_count == 0) $display(" STATUS: ALL TESTS PASSED (100%% EQUIVALENT)");
        else                $display(" STATUS: FAILED (%0d errors)", err_count);
        $display("============================================================");
        $finish;
    end
endmodule
