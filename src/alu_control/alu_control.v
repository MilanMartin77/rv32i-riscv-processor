`timescale 1ns / 1ps

// ============================================================
//  Module  : alu_control
//  Stage   : EX (Execute)
//  Description:
//    Translates the 2-bit ALUOp from the control unit together
//    with funct3 / funct7 fields into a 4-bit ALU operation
//    code consumed by the ALU.  Pure combinational.
// ============================================================

module alu_control (
    input      [1:0] ALUOp,      // from ID/EX pipeline register
    input      [2:0] funct3,     // instr[14:12]
    input      [6:0] funct7,     // instr[31:25]
    output reg [3:0] alu_control // 4-bit operation select for ALU
);

always @(*) begin
    alu_control = 4'b0000; // default: ADD

    case (ALUOp)

        // LW / SW / JAL / JALR / LUI / AUIPC — always ADD
        2'b00: alu_control = 4'b0000;

        // BEQ / BNE — always SUB (result used for equality check)
        2'b01: alu_control = 4'b0001;

        // R-type and I-type ALU — decode from funct3 / funct7
        2'b10: begin
            case (funct3)
                3'b000: // ADD/SUB/ADDI
                    alu_control = (funct7 == 7'b0100000) ? 4'b0001 : 4'b0000;
                3'b111: alu_control = 4'b0010; // AND  / ANDI
                3'b110: alu_control = 4'b0011; // OR   / ORI
                3'b100: alu_control = 4'b0100; // XOR  / XORI
                3'b001: alu_control = 4'b0101; // SLL  / SLLI
                3'b101: // SRL/SRA / SRLI/SRAI
                    alu_control = (funct7 == 7'b0100000) ? 4'b0111 : 4'b0110;
                3'b010: alu_control = 4'b1000; // SLT  / SLTI
                3'b011: alu_control = 4'b1001; // SLTU / SLTIU
                default: alu_control = 4'b0000;
            endcase
        end

        default: alu_control = 4'b0000;

    endcase
end

endmodule
