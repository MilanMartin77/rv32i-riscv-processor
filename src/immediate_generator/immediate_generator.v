`timescale 1ns / 1ps

// ============================================================
//  Module  : immediate_generator
//  Stage   : ID (Instruction Decode)
//  Description:
//    Extracts and sign-extends the immediate field from the
//    32-bit instruction word according to the RISC-V encoding
//    formats (I, S, B, U, J).  Pure combinational.
// ============================================================

module immediate_generator (
    input      [31:0] instr,   // raw instruction from IF/ID register
    output reg [31:0] imm      // sign-extended 32-bit immediate
);

wire [6:0] opcode = instr[6:0];

always @(*) begin
    case (opcode)

        // I-type: ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU, JALR
        7'b0010011,
        7'b0000011,
        7'b1100111:
            imm = {{20{instr[31]}}, instr[31:20]};

        // S-type: SW
        7'b0100011:
            imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

        // B-type: BEQ, BNE
        // bit order: [31] sign | [7] bit11 | [30:25] bits10:5 | [11:8] bits4:1 | 0
        7'b1100011:
            imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};

        // U-type: LUI, AUIPC — upper 20 bits, lower 12 zeroed
        7'b0110111,
        7'b0010111:
            imm = {instr[31:12], 12'b0};

        // J-type: JAL
        // bit order: [31] sign | [19:12] bits19:12 | [20] bit11 | [30:21] bits10:1 | 0
        7'b1101111:
            imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

        default:
            imm = 32'b0;

    endcase
end

endmodule
