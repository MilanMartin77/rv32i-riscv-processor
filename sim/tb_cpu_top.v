`timescale 1ns / 1ps

// ============================================================
//  Testbench — RV32I 5-Stage Pipelined CPU
// ============================================================
module tb_cpu_top;

reg clk;
reg reset;

// Instantiate DUT
cpu_top DUT (
    .clk(clk),
    .reset(reset)
);

// Clock: 10 ns period (100 MHz)
initial clk = 0;
always #5 clk = ~clk;

// Stimulus
initial begin
    $dumpfile("cpu_sim.vcd");
    $dumpvars(0, tb_cpu_top);

    // Assert reset for 3 cycles
    reset = 1;
    @(posedge clk); @(posedge clk); @(posedge clk);
    @(negedge clk);
    reset = 0;

    // Run for 200 cycles then stop
    repeat(200) @(posedge clk);

    $display("Simulation finished at time %0t ns", $time);
    $finish;
end

// Optional: print register contents every 10 cycles
integer cycle_count = 0;
always @(posedge clk) begin
    if (!reset) begin
        cycle_count = cycle_count + 1;
        if (cycle_count % 10 == 0)
            $display("[Cycle %0d]  PC = 0x%08h  Instr = 0x%08h",
                     cycle_count,
                     DUT.pc,
                     DUT.instruction);
    end
end

endmodule
