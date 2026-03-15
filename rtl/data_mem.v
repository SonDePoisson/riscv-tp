// Data Memory (RAM)

module data_mem (
    input  wire        clk,
    input  wire        we,        // write enable
    input  wire [31:0] addr,
    input  wire [31:0] wdata,     // données à écrire
    output wire [31:0] rdata      // données lues
);

    reg [31:0] mem [0:1023];

    wire [9:0] word_addr = addr [11:2];

    assign rdata = mem[word_addr];

    always @(posedge clk) begin
        if (we) begin
            mem[word_addr] <= wdata;
        end
    end

    integer i;
    initial begin
        for (i = 0; i < 1024; i = i + 1)
            mem[i] = 32'd0;
    end

endmodule