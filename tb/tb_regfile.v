`timescale 1ns / 1ps

module tb_regfile;
    reg         clk = 0;
    reg         we;
    reg  [4:0]  rs1_addr, rs2_addr, rd_addr;
    reg  [31:0] rd_data;
    wire [31:0] rs1_data, rs2_data;

    always #5 clk = ~clk;

    regfile dut (.*);  // connexion automatique par nom

    initial begin
        $display("=== Test Register File ===");

        // Test 1 : écrire 42 dans x1
        we = 1; rd_addr = 5'd1; rd_data = 32'd42;
        @(posedge clk); #1;
        rs1_addr = 5'd1; #1;
        $display("x1 = %0d (attendu: 42)", rs1_data);

        // Test 2 : écrire dans x0 → doit rester 0
        we = 1; rd_addr = 5'd0; rd_data = 32'd42;
        @(posedge clk); #1;
        rs1_addr = 5'd0; #1;
        $display("x0 = %0d (attendu: 0)", rs1_data);

        // Test 3 : we = 0 → pas d'écriture
        we = 0; rd_addr = 5'd1; rd_data = 32'd43;
        @(posedge clk); #1;
        rs1_addr = 5'd1; #1;
        $display("x1 = %0d (attendu: 42)", rs1_data);

        // Test 4 : lecture simultanée de 2 registres
        we = 1; rd_addr = 5'd2; rd_data = 32'd43;
        @(posedge clk); #1;

        rs1_addr = 5'd1; #1;
        $display("x1 = %0d (attendu: 42)", rs1_data);
        rs2_addr = 5'd2; #1;
        $display("x2 = %0d (attendu: 43)", rs2_data);

        $finish;
    end
endmodule