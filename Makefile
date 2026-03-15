# RISC-V RV32I Mono-Cycle Processor - Makefile
#
# Usage:
#   make          - compile et lance la simulation
#   make compile  - compile seulement
#   make run      - lance la simulation
#   make wave     - ouvre les chronogrammes surfer
#   make clean    - nettoie les fichiers generés
#
# Pour tester un module individuel :
#   make test_alu
#   make test_regfile

SRCS = rtl/pc.v rtl/regfile.v rtl/alu.v rtl/imm_gen.v \
       rtl/control.v rtl/data_mem.v rtl/instr_mem.v rtl/rv32i_cpu.v
TB   = tb/tb_rv32i.v
SIM  = rv32i_sim
VCD  = rv32i.vcd
PROG = prog/program.hex

.PHONY: all compile run wave clean test_alu test_regfile test_pc test_imm_gen

all: compile run

compile: $(SRCS) $(TB)
	cp $(PROG) program.hex
	iverilog -o $(SIM) $(SRCS) $(TB)

run: $(SIM)
	vvp $(SIM)

wave: $(VCD)
	surfer $(VCD) &

# Tests individuels
test_alu:
	iverilog -o test_alu rtl/alu.v tb/tb_alu.v && vvp test_alu

test_regfile:
	iverilog -o test_regfile rtl/regfile.v tb/tb_regfile.v && vvp test_regfile

test_pc:
	iverilog -o test_pc rtl/pc.v tb/tb_pc.v && vvp test_pc

test_imm_gen:
	iverilog -o test_imm rtl/imm_gen.v tb/tb_imm_gen.v && vvp test_imm
	
clean:
	rm -f $(SIM) $(VCD) program.hex test_alu test_regfile *.vcd
