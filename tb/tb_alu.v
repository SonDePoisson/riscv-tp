`timescale 1ns / 1ps

module tb_alu;
    reg  [31:0] a, b;
    reg  [3:0]  alu_op;
    wire [31:0] result;
    wire        zero;

    alu dut (.a(a), .b(b), .alu_op(alu_op), .result(result), .zero(zero));

    integer pass_count = 0;
    integer fail_count = 0;

    task check(input [31:0] expected, input [127:0] name);
        if (result === expected) begin
            $display("  PASS: %0s = %0d", name, result);
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL: %0s = %0d (expected %0d)", name, result, expected);
            fail_count = fail_count + 1;
        end
    endtask

    initial begin
        $display("=== Test ALU ===");

        // ADD
        a = 32'd10; b = 32'd25; alu_op = 4'b0000; #10;
        check(32'd35, "10 + 25");

        // SUB
        a = 32'd50; b = 32'd18; alu_op = 4'b0001; #10;
        check(32'd32, "50 - 18");

        // AND
        a = 32'hFF00; b = 32'hF0F0; alu_op = 4'b0010; #10;
        check(32'hF000, "FF00 & F0F0");

        // OR
        a = 32'hFF00; b = 32'hF0F0; alu_op = 4'b0011; #10;
        check(32'hFFF0, "FF00 | F0F0");

        // XOR
        a = 32'hFF00; b = 32'hF0F0; alu_op = 4'b0100; #10;
        check(32'h0FF0, "FF00 ^ F0F0");

        // SLT (signed): -1 < 1 → 1
        a = 32'hFFFFFFFF; b = 32'd1; alu_op = 4'b0101; #10;
        check(32'd1, "-1 < 1 (signed)");

        // SLTU (unsigned): 0xFFFFFFFF > 1 → 0
        a = 32'hFFFFFFFF; b = 32'd1; alu_op = 4'b0110; #10;
        check(32'd0, "FFFFFFFF < 1 (unsigned)");

        // SLL: 1 << 4 = 16
        a = 32'd1; b = 32'd4; alu_op = 4'b0111; #10;
        check(32'd16, "1 << 4");

        // SRL: 0x80000000 >> 4 = 0x08000000
        a = 32'h80000000; b = 32'd4; alu_op = 4'b1000; #10;
        check(32'h08000000, "80000000 >> 4 (logical)");

        // SRA: 0x80000000 >>> 4 = 0xF8000000
        a = 32'h80000000; b = 32'd4; alu_op = 4'b1001; #10;
        check(32'hF8000000, "80000000 >>> 4 (arithmetic)");

        // Zero flag
        a = 32'd42; b = 32'd42; alu_op = 4'b0001; #10;
        if (zero === 1'b1)
            $display("  PASS: zero flag (42-42)");
        else
            $display("  FAIL: zero flag should be 1");

        $display("\n%0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end
endmodule