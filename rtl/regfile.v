// Register File
// - 32 registers of 32 bits
// - x0 is hardwired to zero (writes to x0 are ignored)
// - 2 async read ports (combinational)
// - 1 sync write port (on rising edge)

module regfile (
    input  wire clk,
    input  wire we,
    input  wire [4:0] rs1_addr,
    input  wire [4:0] rs2_addr,
    input  wire [4:0] rd_addr,
    input  wire [31:0] rd_data,
    output wire [31:0] rs1_data,
    output wire [31:0] rs2_data
);

    reg [31:0] regs [0:31];
    
    assign rs1_data = (rs1_addr == 5'd0) ? 32'd0 : regs[rs1_addr]; 
    assign rs2_data = (rs2_addr == 5'd0) ? 32'd0 : regs[rs2_addr]; 

    always @(posedge clk) begin
        if (we && rd_addr != 5'd0) begin
            regs[rd_addr] <= rd_data;
        end
    end

    integer i;
    initial begin
        for (i = 0 ; i < 32 ; i = i + 1)
            regs[i] = 32'd0;
    end

endmodule