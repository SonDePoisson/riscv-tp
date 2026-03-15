// Instruction Memory (ROM)

module instr_mem (
    input  wire [31:0] addr,
    output wire [31:0] instr
);

    reg [31:0] mem [0:1023];
    
    wire [9:0] word_addr = addr[11:2];

    assign instr = mem[word_addr];

    initial begin
        $readmemh("program.hex", mem);
    end

endmodule