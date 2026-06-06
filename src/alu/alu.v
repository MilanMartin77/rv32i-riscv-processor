`timescale 1ns / 1ps

// ============================================================
//  Module  : alu
//  Stage   : EX (Execute)
//  Description:
//    32-bit Arithmetic Logic Unit.  Performs 10 operations
//    selected by a 4-bit control signal produced by alu_control.
//    Pure combinational.
// ============================================================

module alu (
    input      [31:0] a,            // operand A (forwarded rs1 or PC)
    input      [31:0] b,            // operand B (forwarded rs2 or immediate)
    input      [3:0]  alu_control,  // operation select
    output reg [31:0] result        // computed result
);

always @(*) begin
    case (alu_control)
        4'b0000: result = a + b;                              // ADD  / ADDI
        4'b0001: result = a - b;                              // SUB
        4'b0010: result = a & b;                              // AND  / ANDI
        4'b0011: result = a | b;                              // OR   / ORI
        4'b0100: result = a ^ b;                              // XOR  / XORI
        4'b0101: result = a << b[4:0];                        // SLL  / SLLI
        4'b0110: result = a >> b[4:0];                        // SRL  / SRLI
        4'b0111: result = $signed(a) >>> b[4:0];              // SRA  / SRAI
        4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT  / SLTI
        4'b1001: result = (a < b)                ? 32'd1 : 32'd0; // SLTU / SLTIU
        default: result = 32'b0;
    endcase
end

endmodule
