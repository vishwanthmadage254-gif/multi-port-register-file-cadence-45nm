// ============================================================================
// Testbench   : tb_4r2w_compare
// Description : Self-checking equivalence testbench verifying BOTH:
//               - Conventional 16x8 4R2W Superscalar Register File
//               - Optimized 2-Bank 16x8 4R2W Superscalar Register File
//               against a golden reference model (directed + write collision +
//               300 randomized superscalar cycles).
// ============================================================================

`timescale 1ns / 1ps

module tb_4r2w_compare;

    localparam DEPTH      = 16;
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 4;
    localparam CLK_PERIOD = 10;

    reg                   clk, rst_n;
    reg                   we1, we2;
    reg  [ADDR_WIDTH-1:0] waddr1, waddr2;
    reg  [DATA_WIDTH-1:0] wdata1, wdata2;
    reg  [ADDR_WIDTH-1:0] raddr1, raddr2, raddr3, raddr4;

    wire [DATA_WIDTH-1:0] base_r1, base_r2, base_r3, base_r4;
    wire [DATA_WIDTH-1:0] opt_r1,  opt_r2,  opt_r3,  opt_r4;

    reg [DATA_WIDTH-1:0] ref_mem [0:DEPTH-1];
    integer i, err_count, test_count, seed;

    multiport_register_file_4r2w #(
        .DEPTH(DEPTH), .DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) dut_4r2w_base (
        .clk(clk), .rst_n(rst_n),
        .write_enable_1(we1), .write_address_1(waddr1), .write_data_1(wdata1),
        .write_enable_2(we2), .write_address_2(waddr2), .write_data_2(wdata2),
        .read_address_1(raddr1), .read_address_2(raddr2),
        .read_address_3(raddr3), .read_address_4(raddr4),
        .read_data_1(base_r1), .read_data_2(base_r2),
        .read_data_3(base_r3), .read_data_4(base_r4)
    );

    multiport_register_file_4r2w_opt #(
        .DEPTH(DEPTH), .DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) dut_4r2w_opt (
        .clk(clk), .rst_n(rst_n),
        .write_enable_1(we1), .write_address_1(waddr1), .write_data_1(wdata1),
        .write_enable_2(we2), .write_address_2(waddr2), .write_data_2(wdata2),
        .read_address_1(raddr1), .read_address_2(raddr2),
        .read_address_3(raddr3), .read_address_4(raddr4),
        .read_data_1(opt_r1), .read_data_2(opt_r2),
        .read_data_3(opt_r3), .read_data_4(opt_r4)
    );

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    initial begin
        $dumpfile("superscalar_4r2w.vcd");
        $dumpvars(0, tb_4r2w_compare);
    end

    task check_all;
        input [255:0] label;
        begin
            #1;
            test_count = test_count + 1;
            if (base_r1 !== ref_mem[raddr1] || opt_r1 !== ref_mem[raddr1]) begin
                $display("[FAIL] %0s P1 addr=%0d ref=%02h base=%02h opt=%02h", label, raddr1, ref_mem[raddr1], base_r1, opt_r1);
                err_count = err_count + 1;
            end
            if (base_r2 !== ref_mem[raddr2] || opt_r2 !== ref_mem[raddr2]) begin
                $display("[FAIL] %0s P2 addr=%0d ref=%02h base=%02h opt=%02h", label, raddr2, ref_mem[raddr2], base_r2, opt_r2);
                err_count = err_count + 1;
            end
            if (base_r3 !== ref_mem[raddr3] || opt_r3 !== ref_mem[raddr3]) begin
                $display("[FAIL] %0s P3 addr=%0d ref=%02h base=%02h opt=%02h", label, raddr3, ref_mem[raddr3], base_r3, opt_r3);
                err_count = err_count + 1;
            end
            if (base_r4 !== ref_mem[raddr4] || opt_r4 !== ref_mem[raddr4]) begin
                $display("[FAIL] %0s P4 addr=%0d ref=%02h base=%02h opt=%02h", label, raddr4, ref_mem[raddr4], base_r4, opt_r4);
                err_count = err_count + 1;
            end
        end
    endtask

    task apply_cycle;
        input                  e1, e2;
        input [ADDR_WIDTH-1:0] wa1, wa2;
        input [DATA_WIDTH-1:0] wd1, wd2;
        input [ADDR_WIDTH-1:0] ra1, ra2, ra3, ra4;
        input [255:0]          label;
        begin
            @(negedge clk);
            we1 = e1; waddr1 = wa1; wdata1 = wd1;
            we2 = e2; waddr2 = wa2; wdata2 = wd2;
            raddr1 = ra1; raddr2 = ra2; raddr3 = ra3; raddr4 = ra4;
            check_all(label);
            @(posedge clk);
            if (e1) ref_mem[wa1] = wd1;
            if (e2) ref_mem[wa2] = wd2; // Port 2 priority on collision
            check_all(label);
        end
    endtask

    initial begin
        err_count = 0; test_count = 0; seed = 32'h2026_4200;
        rst_n = 1'b0; we1 = 0; we2 = 0;
        waddr1 = 0; waddr2 = 0; wdata1 = 0; wdata2 = 0;
        raddr1 = 0; raddr2 = 0; raddr3 = 0; raddr4 = 0;
        for (i = 0; i < DEPTH; i = i + 1) ref_mem[i] = 8'h00;

        repeat (2) @(posedge clk);
        @(negedge clk); rst_n = 1'b1;

        // 1. Dual parallel writes (even + odd bank simultaneously)
        for (i = 0; i < 8; i = i + 1)
            apply_cycle(1'b1, 1'b1, (i*2), (i*2 + 1), (8'h10 + i), (8'h80 + i),
                        (i*2), (i*2 + 1), 4'd0, 4'd15, "Dual_Write_Interleaved");

        // 2. Dual parallel writes to SAME bank (different even addresses)
        apply_cycle(1'b1, 1'b1, 4'd2, 4'd6, 8'hAA, 8'hBB, 4'd2, 4'd6, 4'd0, 4'd14, "Same_Bank_Even");

        // 3. Dual parallel writes to SAME bank (different odd addresses)
        apply_cycle(1'b1, 1'b1, 4'd3, 4'd9, 8'hCC, 8'hDD, 4'd3, 4'd9, 4'd1, 4'd15, "Same_Bank_Odd");

        // 4. Write collision on SAME address (Port 2 must win)
        apply_cycle(1'b1, 1'b1, 4'd4, 4'd4, 8'h11, 8'hEE, 4'd4, 4'd4, 4'd4, 4'd4, "Write_Collision_Even");
        apply_cycle(1'b1, 1'b1, 4'd15, 4'd15, 8'h22, 8'hFF, 4'd15, 4'd15, 4'd0, 4'd15, "Write_Collision_Odd");

        // 5. 300 randomized superscalar cycles
        for (i = 0; i < 300; i = i + 1)
            apply_cycle($random(seed) & 1'b1, $random(seed) & 1'b1,
                        $random(seed) & 4'hF, $random(seed) & 4'hF,
                        $random(seed) & 8'hFF, $random(seed) & 8'hFF,
                        $random(seed) & 4'hF, $random(seed) & 4'hF,
                        $random(seed) & 4'hF, $random(seed) & 4'hF, "Random_4R2W");

        $display("============================================================");
        $display(" 4R2W Superscalar Baseline vs Optimized | Checks: %0d | Errors: %0d", test_count, err_count);
        if (err_count == 0) $display(" STATUS: ALL TESTS PASSED (100%% EQUIVALENT)");
        else                $display(" STATUS: FAILED (%0d errors)", err_count);
        $display("============================================================");
        $finish;
    end
endmodule
