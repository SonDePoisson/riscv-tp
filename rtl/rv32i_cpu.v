// RISC-V RV32I Single-Cycle Processor - Top Module
//
// Datapath:
//   PC -> Instr Mem -> Decoder -> RegFile -> ALU -> Data Mem -> Writeback
//
// All modules are wired here with the appropriate muxes

module rv32i_cpu (
    input wire clk,
    input wire rst_n
);

    // =============================================
    // Wires
    // =============================================

    // PC
    wire [31:0] pc_current;
    wire [31:0] pc_plus4;
    wire        branch_taken;
    wire [31:0] branch_target;

    // Instruction
    wire [31:0] instr;
    wire [6:0]  opcode  = instr[6:0];
    wire [4:0]  rd      = instr[11:7];
    wire [2:0]  funct3  = instr[14:12];
    wire [4:0]  rs1     = instr[19:15];
    wire [4:0]  rs2     = instr[24:20];
    wire [6:0]  funct7  = instr[31:25];

    // Control signals
    wire        reg_we, mem_we, mem_to_reg, alu_src;
    wire [3:0]  alu_op;
    wire [2:0]  imm_src;
    wire        ctrl_branch, jump, jalr_flag, lui_flag, auipc_flag;

    // Data paths
    wire [31:0] rs1_data, rs2_data;
    wire [31:0] imm;
    wire [31:0] alu_input_b;
    wire [31:0] alu_result;
    wire        alu_zero;
    wire [31:0] mem_rdata;
    wire [31:0] rd_data;

    // =============================================
    // PC + 4
    // =============================================
    assign pc_plus4 = pc_current + 32'd4;

    // =============================================
    // Branch logic
    // =============================================
    reg branch_condition;

    always @(*) begin
        case (funct3)
            3'b000:  branch_condition =  alu_zero;           // BEQ
            3'b001:  branch_condition = !alu_zero;           // BNE
            3'b100:  branch_condition =  alu_result[0];      // BLT
            3'b101:  branch_condition = !alu_result[0];      // BGE
            3'b110:  branch_condition =  alu_result[0];      // BLTU
            3'b111:  branch_condition = !alu_result[0];      // BGEU
            default: branch_condition = 1'b0;
        endcase
    end

    assign branch_taken = jump | (ctrl_branch & branch_condition);

    // Branch target: PC+imm for branches/JAL, rs1+imm for JALR
    assign branch_target = jalr_flag ? (alu_result & ~32'd1) : (pc_current + imm);

    // =============================================
    // Write-back mux: what goes into rd?
    // =============================================
    // Priority: LUI > AUIPC > JAL/JALR (PC+4) > MEM load > ALU result
    assign rd_data = lui_flag   ? imm :
                     auipc_flag ? (pc_current + imm) :
                     jump       ? pc_plus4 :
                     mem_to_reg ? mem_rdata :
                                  alu_result;

    // =============================================
    // ALU input B mux
    // =============================================
    assign alu_input_b = alu_src ? imm : rs2_data;

    // =============================================
    // Module instantiations
    // =============================================

    pc u_pc (
        .clk           (clk),
        .rst_n         (rst_n),
        .branch_taken  (branch_taken),
        .branch_target (branch_target),
        .pc_out        (pc_current)
    );

    instr_mem u_imem (
        .addr  (pc_current),
        .instr (instr)
    );

    control u_ctrl (
        .opcode     (opcode),
        .funct3     (funct3),
        .funct7     (funct7),
        .reg_we     (reg_we),
        .mem_we     (mem_we),
        .mem_to_reg (mem_to_reg),
        .alu_src    (alu_src),
        .alu_op     (alu_op),
        .imm_src    (imm_src),
        .branch     (ctrl_branch),
        .jump       (jump),
        .jalr       (jalr_flag),
        .lui        (lui_flag),
        .auipc      (auipc_flag)
    );

    regfile u_regfile (
        .clk      (clk),
        .we       (reg_we),
        .rs1_addr (rs1),
        .rs2_addr (rs2),
        .rd_addr  (rd),
        .rd_data  (rd_data),
        .rs1_data (rs1_data),
        .rs2_data (rs2_data)
    );

    imm_gen u_imm_gen (
        .instr   (instr),
        .imm_src (imm_src),
        .imm_out (imm)
    );

    alu u_alu (
        .a      (rs1_data),
        .b      (alu_input_b),
        .alu_op (alu_op),
        .result (alu_result),
        .zero   (alu_zero)
    );

    data_mem u_dmem (
        .clk   (clk),
        .we    (mem_we),
        .addr  (alu_result),
        .wdata (rs2_data),
        .rdata (mem_rdata)
    );

endmodule
