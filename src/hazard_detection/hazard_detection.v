`timescale 1ns / 1ps

// ============================================================
//  Module  : hazard_detection
//  Stage   : ID (feeds stall signal back to IF and ID)
//  Description:
//    Detects load-use data hazards — when a LW instruction in
//    the EX stage produces a value that the immediately
//    following instruction needs as a source operand.
//    Inserts a single pipeline bubble (stall) to resolve it.
// ============================================================

module hazard_detection (
    input        IDEX_memread,   // EX-stage instruction is a load
    input  [4:0] IDEX_rd,        // destination register of that load
    input  [4:0] IFID_rs1,       // source register 1 of ID-stage instruction
    input  [4:0] IFID_rs2,       // source register 2 of ID-stage instruction
    output reg   stall           // 1 = insert bubble; freeze IF and ID
);

always @(*) begin
    if (IDEX_memread &&
        (IDEX_rd != 5'b0) &&
        ((IDEX_rd == IFID_rs1) || (IDEX_rd == IFID_rs2)))
        stall = 1'b1;
    else
        stall = 1'b0;
end

endmodule
