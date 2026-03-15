// Testbench for RV32I Single-Cycle CPU
// Runs the "sum 1 to 10" program and checks the result

`timescale 1ns / 1ps

module tb_rv32i;

    reg clk;
    reg rst_n;

    // Instantiate CPU
    rv32i_cpu dut (
        .clk   (clk),
        .rst_n (rst_n)
    );

    // Clock generation: 10ns period (100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    // Monitor: print state each cycle
    integer cycle_count;

    initial begin
        // Dump waveforms for GTKWave
        $dumpfile("rv32i.vcd");
        $dumpvars(0, tb_rv32i);

        cycle_count = 0;

        // Reset
        rst_n = 0;
        #20;
        rst_n = 1;

        $display("=== RISC-V RV32I CPU Simulation ===");
        $display("Program: Sum of 1 to 10 (expected result: 55 = 0x37)");
        $display("");
        $display("Cycle | PC       | Instruction | x10(sum) | x11(i)   | x12(lim)");
        $display("------+----------+-------------+----------+----------+---------");

        // Run for enough cycles
        // 3 setup + 10 loop iterations * 3 instructions + 1 store = ~34 cycles
        repeat (50) begin
            @(posedge clk);
            cycle_count = cycle_count + 1;
            $display("  %3d | %08h |  %08h  | %8d | %8d | %8d",
                cycle_count,
                dut.pc_current,
                dut.instr,
                dut.u_regfile.regs[10],  // x10 = sum
                dut.u_regfile.regs[11],  // x11 = i
                dut.u_regfile.regs[12]   // x12 = limit
            );

            // Check if we've reached the SW instruction (program done)
            if (dut.instr == 32'h00A02023) begin
                $display("");
                $display("=== Program complete! ===");
                $display("x10 (sum) = %0d (expected 55)", dut.u_regfile.regs[10]);

                // Wait one more cycle for the store to execute
                @(posedge clk);
                $display("mem[0]    = %0d", dut.u_dmem.mem[0]);

                if (dut.u_regfile.regs[10] == 55) begin
                    $display("");
                    $display(">>> TEST PASSED <<<");
                end else begin
                    $display("");
                    $display(">>> TEST FAILED <<<");
                    $display("Expected 55, got %0d", dut.u_regfile.regs[10]);
                end
                $finish;
            end
        end

        $display("");
        $display(">>> TIMEOUT - program did not complete in 50 cycles <<<");
        $finish;
    end

endmodule
