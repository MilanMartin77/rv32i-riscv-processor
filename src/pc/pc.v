`timescale 1ns / 1ps

// ============================================================
//  Module  : pc (Program Counter)
//  Stage   : IF (Instruction Fetch)
//  Description:
//    Holds the current instruction address. On reset it returns
//    to address 0x00000000.  If next_pc contains unknown (X)
//    bits it holds its current value to prevent propagation of
//    undefined state through the pipeline.
// ============================================================

module pc (
    input             clk,
    input             reset,
    input      [31:0] next_pc,   // next address from PC-select logic
    output reg [31:0] pc         // current address sent to instruction memory
);

always @(posedge clk or posedge reset) begin
    if (reset)
        pc <= 32'b0;
    else if (^next_pc === 1'bx)   // guard against X propagation
        pc <= pc;
    else
        pc <= next_pc;
end

endmodule
