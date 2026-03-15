`timescale 1ns / 1ps

module tb_imm_gen;
    reg [31:0] instr;     // instruction complète
    reg [2:0]  imm_src;   // sélection du format
    wire  [31:0] imm_out;    // immédiat étendu à 32 bits

    imm_gen dut (.*);  // connexion automatique par nom

    initial begin
        $display("=== Test Immediate Generator File ===");

        // Test 1 : addi x10, x0, 42 (I-Type : 3'd0)
        instr = 32'h02A00513 ; imm_src = 3'd0; #1;
        $display("x1 = %0d (attendu: 42)", imm_out);

        // Test 2 : addi x1, x0, -1 (I-Type : 3'd0)
        instr = 32'hFFF00093 ; imm_src = 3'd0; #1;
        $display("x1 = %0d (attendu: -1)", $signed(imm_out));

        // Test 3 : sw x10, 8(x0) (S-Type : 3'd1)
        instr = 32'h00A02423 ; imm_src = 3'd1; #1;
        $display("x1 = %0d (attendu: 8)", imm_out);

        // Test 4 : lui x1, 0x12345 (U-Type : 3'd3)
        instr = 32'h123450B7 ; imm_src = 3'd3; #1;
        $display("x1 = %0x (attendu: 0x12345000)", imm_out);

        $finish;
    end
endmodule