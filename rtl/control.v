// Control Unit / Decoder
// Decodes the instruction and generates control signals for all datapath muxes
//
// Supported instructions:
//   R-type:  ADD, SUB, AND, OR, XOR, SLT, SLTU, SLL, SRL, SRA
//   I-type:  ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI, LW, JALR
//   S-type:  SW
//   B-type:  BEQ, BNE, BLT, BGE, BLTU, BGEU
//   U-type:  LUI, AUIPC
//   J-type:  JAL

module control (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    output reg        reg_we,       // register file write enable
    output reg        mem_we,       // data memory write enable
    output reg        mem_to_reg,   // 1 = write memory data to reg, 0 = write ALU result
    output reg        alu_src,      // 1 = ALU input B is immediate, 0 = rs2
    output reg  [3:0] alu_op,       // ALU operation select
    output reg  [2:0] imm_src,      // immediate format select
    output reg        branch,       // branch instruction flag
    output reg        jump,         // JAL/JALR flag
    output reg        jalr,         // JALR (uses rs1+imm, not PC+imm)
    output reg        lui,          // LUI flag (bypass ALU, load upper imm)
    output reg        auipc        // AUIPC flag
);

    // Opcode definitions
    localparam OP_R      = 7'b0110011;
    localparam OP_I_ALU  = 7'b0010011;
    localparam OP_LW     = 7'b0000011;
    localparam OP_SW     = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;

    always @(*) begin
        // Defaults: do nothing
        reg_we     = 1'b0;
        mem_we     = 1'b0;
        mem_to_reg = 1'b0;
        alu_src    = 1'b0;
        alu_op     = 4'b0000;
        imm_src    = 3'b000;
        branch     = 1'b0;
        jump       = 1'b0;
        jalr       = 1'b0;
        lui        = 1'b0;
        auipc      = 1'b0;

        case (opcode)
            // ---- R-type (register-register) ----
            OP_R: begin
                reg_we  = 1'b1;
                alu_src = 1'b0; // rs2
                case (funct3)
                    3'b000: alu_op = (funct7[5]) ? 4'b0001 : 4'b0000; // SUB / ADD
                    3'b111: alu_op = 4'b0010; // AND
                    3'b110: alu_op = 4'b0011; // OR
                    3'b100: alu_op = 4'b0100; // XOR
                    3'b010: alu_op = 4'b0101; // SLT
                    3'b011: alu_op = 4'b0110; // SLTU
                    3'b001: alu_op = 4'b0111; // SLL
                    3'b101: alu_op = (funct7[5]) ? 4'b1001 : 4'b1000; // SRA / SRL
                    default: alu_op = 4'b0000;
                endcase
            end

            // ---- I-type ALU (immediate) ----
            OP_I_ALU: begin
                reg_we  = 1'b1;
                alu_src = 1'b1; // immediate
                imm_src = 3'b000;
                case (funct3)
                    3'b000: alu_op = 4'b0000; // ADDI
                    3'b111: alu_op = 4'b0010; // ANDI
                    3'b110: alu_op = 4'b0011; // ORI
                    3'b100: alu_op = 4'b0100; // XORI
                    3'b010: alu_op = 4'b0101; // SLTI
                    3'b011: alu_op = 4'b0110; // SLTIU
                    3'b001: alu_op = 4'b0111; // SLLI
                    3'b101: alu_op = (funct7[5]) ? 4'b1001 : 4'b1000; // SRAI / SRLI
                    default: alu_op = 4'b0000;
                endcase
            end

            // ---- Load Word ----
            OP_LW: begin
                reg_we     = 1'b1;
                alu_src    = 1'b1; // rs1 + imm = address
                alu_op     = 4'b0000; // ADD
                imm_src    = 3'b000;
                mem_to_reg = 1'b1;
            end

            // ---- Store Word ----
            OP_SW: begin
                mem_we  = 1'b1;
                alu_src = 1'b1; // rs1 + imm = address
                alu_op  = 4'b0000; // ADD
                imm_src = 3'b001;
            end

            // ---- Branch ----
            OP_BRANCH: begin
                branch  = 1'b1;
                alu_src = 1'b0; // compare rs1 and rs2
                imm_src = 3'b010;
                // ALU does subtraction for comparison
                case (funct3)
                    3'b000: alu_op = 4'b0001; // BEQ  (SUB, check zero)
                    3'b001: alu_op = 4'b0001; // BNE  (SUB, check !zero)
                    3'b100: alu_op = 4'b0101; // BLT  (SLT)
                    3'b101: alu_op = 4'b0101; // BGE  (SLT, invert)
                    3'b110: alu_op = 4'b0110; // BLTU (SLTU)
                    3'b111: alu_op = 4'b0110; // BGEU (SLTU, invert)
                    default: alu_op = 4'b0001;
                endcase
            end

            // ---- JAL ----
            OP_JAL: begin
                reg_we  = 1'b1; // write PC+4 to rd
                jump    = 1'b1;
                imm_src = 3'b100;
            end

            // ---- JALR ----
            OP_JALR: begin
                reg_we  = 1'b1;
                jump    = 1'b1;
                jalr    = 1'b1;
                alu_src = 1'b1;
                alu_op  = 4'b0000; // ADD (rs1 + imm)
                imm_src = 3'b000;
            end

            // ---- LUI ----
            OP_LUI: begin
                reg_we  = 1'b1;
                lui     = 1'b1;
                imm_src = 3'b011;
            end

            // ---- AUIPC ----
            OP_AUIPC: begin
                reg_we  = 1'b1;
                auipc   = 1'b1;
                imm_src = 3'b011;
            end

            default: begin
                // NOP / unknown instruction
            end
        endcase
    end

endmodule
