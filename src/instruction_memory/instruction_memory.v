`timescale 1ns / 1ps

// ============================================================
//  Module  : instruction_memory
//  Stage   : IF (Instruction Fetch)
//  Description:
//    Read-only instruction memory (256 × 32-bit words = 1 KB).
//    Loaded at simulation start from "program.mem" (hex format,
//    one 32-bit word per line).  Word-aligned access — the two
//    LSBs of the byte address are ignored.
// ============================================================

module instruction_memory (
    input  [31:0] addr,    // byte address from PC
    output [31:0] instr    // 32-bit instruction word
);

reg [31:0] memory [0:255];
integer i;

initial begin
    for (i = 0; i < 256; i = i + 1)
        memory[i] = 32'b0;

    $display("[instruction_memory] Loading program.mem ...");
    $readmemh("program.mem", memory);
    $display("[instruction_memory] First instruction = 0x%08h", memory[0]);
end

// Word-aligned: strip byte-offset bits [1:0], use bits [9:2] as word index
assign instr = memory[addr[9:2]];

endmodule
