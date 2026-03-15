#!/usr/bin/env python3
"""
Mini assembleur RISC-V RV32I → hex
Usage: python3 asm.py > prog/program.hex
"""

# Registres
REGS = {f'x{i}': i for i in range(32)}
REGS.update({'zero': 0, 'ra': 1, 'sp': 2, 'gp': 3, 'tp': 4,
             't0': 5, 't1': 6, 't2': 7, 's0': 8, 'fp': 8,
             's1': 9, 'a0': 10, 'a1': 11, 'a2': 12, 'a3': 13,
             'a4': 14, 'a5': 15, 'a6': 16, 'a7': 17,
             's2': 18, 's3': 19, 's4': 20, 's5': 21,
             's6': 22, 's7': 23, 's8': 24, 's9': 25,
             's10': 26, 's11': 27, 't3': 28, 't4': 29,
             't5': 30, 't6': 31})


def r_type(funct7, rs2, rs1, funct3, rd):
    return (funct7 << 25) | (REGS[rs2] << 20) | (REGS[rs1] << 15) | \
           (funct3 << 12) | (REGS[rd] << 7) | 0x33

def i_type(imm, rs1, funct3, rd, opcode=0x13):
    return ((imm & 0xFFF) << 20) | (REGS[rs1] << 15) | \
           (funct3 << 12) | (REGS[rd] << 7) | opcode

def s_type(imm, rs2, rs1, funct3=0x2):
    return (((imm >> 5) & 0x7F) << 25) | (REGS[rs2] << 20) | \
           (REGS[rs1] << 15) | (funct3 << 12) | ((imm & 0x1F) << 7) | 0x23

def b_type(imm, rs2, rs1, funct3):
    imm = imm & 0x1FFF
    return (((imm >> 12) & 1) << 31) | (((imm >> 5) & 0x3F) << 25) | \
           (REGS[rs2] << 20) | (REGS[rs1] << 15) | (funct3 << 12) | \
           (((imm >> 1) & 0xF) << 8) | (((imm >> 11) & 1) << 7) | 0x63

def u_type(imm, rd, opcode):
    return ((imm & 0xFFFFF) << 12) | (REGS[rd] << 7) | opcode

def j_type(imm, rd):
    imm = imm & 0x1FFFFF
    return (((imm >> 20) & 1) << 31) | (((imm >> 1) & 0x3FF) << 21) | \
           (((imm >> 11) & 1) << 20) | (((imm >> 12) & 0xFF) << 12) | \
           (REGS[rd] << 7) | 0x6F


# Helpers lisibles
def ADD(rd, rs1, rs2):   return r_type(0x00, rs2, rs1, 0, rd)
def SUB(rd, rs1, rs2):   return r_type(0x20, rs2, rs1, 0, rd)
def AND(rd, rs1, rs2):   return r_type(0x00, rs2, rs1, 7, rd)
def OR(rd, rs1, rs2):    return r_type(0x00, rs2, rs1, 6, rd)
def XOR(rd, rs1, rs2):   return r_type(0x00, rs2, rs1, 4, rd)
def SLT(rd, rs1, rs2):   return r_type(0x00, rs2, rs1, 2, rd)
def SLTU(rd, rs1, rs2):  return r_type(0x00, rs2, rs1, 3, rd)
def SLL(rd, rs1, rs2):   return r_type(0x00, rs2, rs1, 1, rd)
def SRL(rd, rs1, rs2):   return r_type(0x00, rs2, rs1, 5, rd)
def SRA(rd, rs1, rs2):   return r_type(0x20, rs2, rs1, 5, rd)

def ADDI(rd, rs1, imm):  return i_type(imm, rs1, 0, rd)
def ANDI(rd, rs1, imm):  return i_type(imm, rs1, 7, rd)
def ORI(rd, rs1, imm):   return i_type(imm, rs1, 6, rd)
def XORI(rd, rs1, imm):  return i_type(imm, rs1, 4, rd)
def SLTI(rd, rs1, imm):  return i_type(imm, rs1, 2, rd)
def SLTIU(rd, rs1, imm): return i_type(imm, rs1, 3, rd)

def LW(rd, rs1, imm):    return i_type(imm, rs1, 2, rd, 0x03)
def SW(rs2, rs1, imm):   return s_type(imm, rs2, rs1)
def JALR(rd, rs1, imm):  return i_type(imm, rs1, 0, rd, 0x67)

def BEQ(rs1, rs2, imm):  return b_type(imm, rs2, rs1, 0)
def BNE(rs1, rs2, imm):  return b_type(imm, rs2, rs1, 1)
def BLT(rs1, rs2, imm):  return b_type(imm, rs2, rs1, 4)
def BGE(rs1, rs2, imm):  return b_type(imm, rs2, rs1, 5)
def BLTU(rs1, rs2, imm): return b_type(imm, rs2, rs1, 6)
def BGEU(rs1, rs2, imm): return b_type(imm, rs2, rs1, 7)

def JAL(rd, imm):        return j_type(imm, rd)
def LUI(rd, imm):        return u_type(imm, rd, 0x37)
def AUIPC(rd, imm):      return u_type(imm, rd, 0x17)

# Pseudo-instructions
def NOP():               return ADDI('x0', 'x0', 0)
def MV(rd, rs1):         return ADDI(rd, rs1, 0)
def LI(rd, imm):         return ADDI(rd, 'x0', imm)


# ======================================
# Programme : Somme de 1 à 10
# ======================================
if __name__ == '__main__':
    prog = [
        (ADDI('x10', 'x0', 0),    "sum = 0"),
        (ADDI('x11', 'x0', 1),    "i = 1"),
        (ADDI('x12', 'x0', 11),   "limit = 11"),
        (ADD('x10', 'x10', 'x11'), "sum += i"),
        (ADDI('x11', 'x11', 1),   "i++"),
        (BNE('x11', 'x12', -8),   "loop back if i != limit"),
        (SW('x10', 'x0', 0),      "store result at mem[0]"),
    ]

    for instr, comment in prog:
        print(f"{instr:08X} // {comment}")
