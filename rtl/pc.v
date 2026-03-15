// Program Counter 
// - Increments by 4 each clock cycle (sequential execution)
// - Loads branch_target when branch_taken is asserted
// - Resets to 0

module pc (
    input  wire        clk,
    input  wire        rst_n,          // reset actif bas
    input  wire        branch_taken,   // 1 = on branche
    input  wire [31:0] branch_target,  // adresse de destination
    output reg  [31:0] pc_out          // adresse courante
);
    always @(posedge clk) begin
        if (!rst_n)
            pc_out <= 32'd0;    
        else if (branch_taken)
            pc_out <= branch_target;
        else
            pc_out <= pc_out + 32'd4;
    end
endmodule