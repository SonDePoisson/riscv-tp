`timescale 1ns / 1ps

module tb_pc;
    reg         clk = 0;
    reg         rst_n;
    reg         branch_taken;
    reg  [31:0] branch_target;
    wire [31:0] pc_out;

    always #5 clk = ~clk;

    pc dut (.*);  // connexion automatique par nom

    initial begin
        $display("=== Test Register File ===");

        // Test 1 : Après Reset pc_out = 0
        rst_n = 0;
        @(posedge clk); #1;
        $display("x1 = %0d (attendu: 0)", pc_out);

        // Test 2 : A t+1 pc_out = pc_out + 4
        rst_n = 1;
        @(posedge clk); #5;
        $display("x1 = %0d (attendu: 4)", pc_out);

        // Test 3 : Branchement vers adresse
        branch_taken = 1 ; branch_target = 32'd3;
        @(posedge clk); #5;
        $display("x1 = %0d (attendu: 3)", pc_out);

        $finish;
    end
endmodule