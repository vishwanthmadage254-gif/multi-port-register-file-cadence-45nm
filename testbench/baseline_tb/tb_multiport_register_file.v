// ============================================================================
// Testbench   : tb_multiport_register_file
// Description : Self-checking testbench with golden reference model covering
//               all directed and randomized verification cases from the
//               project roadmap (Section 8.1).
// Compatibility: Cadence Xcelium (xrun), Incisive (irun), and Vivado 2018
// ============================================================================

`timescale 1ns / 1ps

module tb_multiport_register_file;

    localparam DEPTH      = 16;
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 4;
    localparam CLK_PERIOD = 10; // 100 MHz (10 ns)

    reg                   clk;
    reg                   rst_n;
    reg                   write_enable;
    reg  [ADDR_WIDTH-1:0] write_address;
    reg  [DATA_WIDTH-1:0] write_data;
    reg  [ADDR_WIDTH-1:0] read_address_1;
    reg  [ADDR_WIDTH-1:0] read_address_2;
    wire [DATA_WIDTH-1:0] read_data_1;
    wire [DATA_WIDTH-1:0] read_data_2;

    // Golden reference model
    reg [DATA_WIDTH-1:0] ref_mem [0:DEPTH-1];

    integer i;
    integer err_count;
    integer test_count;
    integer seed;

    // DUT instantiation
    multiport_register_file #(
        .DEPTH      (DEPTH),
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .write_enable   (write_enable),
        .write_address  (write_address),
        .write_data     (write_data),
        .read_address_1 (read_address_1),
        .read_address_2 (read_address_2),
        .read_data_1    (read_data_1),
        .read_data_2    (read_data_2)
    );

    // Clock generation
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // VCD waveform dump (works in Xcelium/SimVision and standard viewers)
    initial begin
        $dumpfile("baseline_2r1w.vcd");
        $dumpvars(0, tb_multiport_register_file);
    end

    // Task: Check both read ports against reference model
    task check_reads;
        input [255:0] label;
        begin
            #1; // Allow combinational read path to settle
            test_count = test_count + 1;
            if (read_data_1 !== ref_mem[read_address_1]) begin
                $display("[FAIL] %0s | Port1 addr=%0d expected=0x%02h got=0x%02h @ %0t ns",
                         label, read_address_1, ref_mem[read_address_1], read_data_1, $time);
                err_count = err_count + 1;
            end
            if (read_data_2 !== ref_mem[read_address_2]) begin
                $display("[FAIL] %0s | Port2 addr=%0d expected=0x%02h got=0x%02h @ %0t ns",
                         label, read_address_2, ref_mem[read_address_2], read_data_2, $time);
                err_count = err_count + 1;
            end
        end
    endtask

    // Task: Perform one synchronous cycle and update reference model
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

            // Check combinational read BEFORE rising clock edge
            check_reads(label);

            @(posedge clk);
            if (we) begin
                ref_mem[waddr] = wdata;
            end

            // Check combinational read AFTER rising clock edge
            check_reads(label);
        end
    endtask

    initial begin
        err_count      = 0;
        test_count     = 0;
        seed           = 32'h2026_1211;
        rst_n          = 1'b0;
        write_enable   = 1'b0;
        write_address  = 4'd0;
        write_data     = 8'h00;
        read_address_1 = 4'd0;
        read_address_2 = 4'd0;

        for (i = 0; i < DEPTH; i = i + 1) begin
            ref_mem[i] = 8'h00;
        end

        $display("============================================================");
        $display(" Starting Baseline 16x8 2R1W Register File Verification");
        $display("============================================================");

        // Hold reset for 2 cycles
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        // 1. Verify reset cleared all 16 registers
        for (i = 0; i < DEPTH; i = i + 1) begin
            read_address_1 = i[ADDR_WIDTH-1:0];
            read_address_2 = (DEPTH - 1 - i);
            check_reads("Reset_Zero_Check");
        end

        // 2. Write each register (0..15) with distinct patterns
        for (i = 0; i < DEPTH; i = i + 1) begin
            apply_cycle(1'b1, i[ADDR_WIDTH-1:0], (8'hA0 + i[7:0]), i[ADDR_WIDTH-1:0], 4'd0, "Write_All_Regs");
        end

        // 3. Read each register on Port 1 and Port 2 independently
        for (i = 0; i < DEPTH; i = i + 1) begin
            apply_cycle(1'b0, 4'd0, 8'h00, i[ADDR_WIDTH-1:0], (15 - i), "Dual_Diff_Read");
        end

        // 4. Read the same address on both ports
        for (i = 0; i < DEPTH; i = i + 1) begin
            apply_cycle(1'b0, 4'd0, 8'h00, i[ADDR_WIDTH-1:0], i[ADDR_WIDTH-1:0], "Dual_Same_Read");
        end

        // 5. Write disabled: verify no register changes
        apply_cycle(1'b0, 4'd5, 8'hFF, 4'd5, 4'd5, "Write_Disabled");

        // 6. Repeated writes to one address (addr 7)
        apply_cycle(1'b1, 4'd7, 8'h11, 4'd7, 4'd7, "Repeat_Write_1");
        apply_cycle(1'b1, 4'd7, 8'h22, 4'd7, 4'd7, "Repeat_Write_2");
        apply_cycle(1'b1, 4'd7, 8'h33, 4'd7, 4'd7, "Repeat_Write_3");

        // 7. Read and write different addresses simultaneously
        apply_cycle(1'b1, 4'd3, 8'h5A, 4'd7, 4'd12, "RW_Diff_Addr");

        // 8. Read and write SAME address (boundary 0 and 15 included)
        apply_cycle(1'b1, 4'd0,  8'hDE, 4'd0,  4'd0,  "RW_Same_Addr_0");
        apply_cycle(1'b1, 4'd15, 8'hAD, 4'd15, 4'd15, "RW_Same_Addr_15");

        // 9. Randomized stress test (200 cycles)
        for (i = 0; i < 200; i = i + 1) begin
            apply_cycle(
                $random(seed) & 1'b1,
                $random(seed) & 4'hF,
                $random(seed) & 8'hFF,
                $random(seed) & 4'hF,
                $random(seed) & 4'hF,
                "Random_Stress"
            );
        end

        $display("============================================================");
        $display(" Verification Complete | Checks: %0d | Errors: %0d", test_count, err_count);
        if (err_count == 0) begin
            $display(" STATUS: ALL TESTS PASSED");
        end else begin
            $display(" STATUS: FAILED (%0d errors)", err_count);
        end
        $display("============================================================");

        $finish;
    end

endmodule
