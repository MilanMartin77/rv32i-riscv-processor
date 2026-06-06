`timescale 1ns / 1ps

// ============================================================
//  Module  : forwarding_unit
//  Stage   : EX (controls forwarding MUXes)
//  Description:
//    Detects data hazards that can be resolved by forwarding
//    and drives the forwardA / forwardB select signals for the
//    two ALU-input multiplexers in the EX stage.
//
//    Priority: EX/MEM forwarding beats MEM/WB forwarding.
// ============================================================

module forwarding_unit (
    input        EXMEM_regwrite,   // EX/MEM stage has a register write
    input        MEMWB_regwrite,   // MEM/WB stage has a register write
    input  [4:0] EXMEM_rd,         // destination register in EX/MEM
    input  [4:0] MEMWB_rd,         // destination register in MEM/WB
    input  [4:0] IDEX_rs1,         // source 1 in current EX instruction
    input  [4:0] IDEX_rs2,         // source 2 in current EX instruction
    output reg [1:0] forwardA,     // MUX select for ALU input A
    output reg [1:0] forwardB      // MUX select for ALU input B
);

// forwardX encoding:
//   2'b00 → use register-file value (no hazard)
//   2'b10 → forward from EX/MEM ALU result
//   2'b01 → forward from MEM/WB write-back data

always @(*) begin
    forwardA = 2'b00;
    forwardB = 2'b00;

    // --- EX/MEM forwarding (highest priority) ---
    if (EXMEM_regwrite && (EXMEM_rd != 5'b0) && (EXMEM_rd == IDEX_rs1))
        forwardA = 2'b10;

    if (EXMEM_regwrite && (EXMEM_rd != 5'b0) && (EXMEM_rd == IDEX_rs2))
        forwardB = 2'b10;

    // --- MEM/WB forwarding (only if EX/MEM did not already forward) ---
    if (MEMWB_regwrite && (MEMWB_rd != 5'b0) &&
        !(EXMEM_regwrite && (EXMEM_rd != 5'b0) && (EXMEM_rd == IDEX_rs1)) &&
        (MEMWB_rd == IDEX_rs1))
        forwardA = 2'b01;

    if (MEMWB_regwrite && (MEMWB_rd != 5'b0) &&
        !(EXMEM_regwrite && (EXMEM_rd != 5'b0) && (EXMEM_rd == IDEX_rs2)) &&
        (MEMWB_rd == IDEX_rs2))
        forwardB = 2'b01;
end

endmodule
